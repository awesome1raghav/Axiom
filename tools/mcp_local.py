"""Call the project's configured local MCP servers over their stdio protocol.

This is development tooling, not part of AXIOM's runtime. It never stops the
application runner; only the short-lived MCP child it starts is closed.
"""
import argparse
import json
import queue
import re
import subprocess
import threading
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1] / "axiom"
COMMANDS = {
    "serverpod": [
        r"C:\Users\ragha\AppData\Local\Dart\install\app-bundles\serverpod_cli\hosted\4.2.0\bundle\bin\serverpod.exe",
        "mcp-server", "--server-dir", "axiom_server",
    ],
    "dart": [r"C:\Users\ragha\develop\flutter\bin\cache\dart-sdk\bin\dart.exe", "mcp-server"],
}


def main():
    parser = argparse.ArgumentParser()
    parser.add_argument("server", choices=COMMANDS)
    parser.add_argument("--method", default="tools/list")
    parser.add_argument("--params", default="{}")
    parser.add_argument("--params-file")
    parser.add_argument("--output")
    parser.add_argument("--connect-dtd-file")
    parser.add_argument("--timeout", type=int, default=90)
    args = parser.parse_args()
    proc = subprocess.Popen(COMMANDS[args.server], cwd=ROOT, stdin=subprocess.PIPE,
                            stdout=subprocess.PIPE, stderr=subprocess.PIPE,
                            text=True, encoding="utf-8", creationflags=subprocess.CREATE_NO_WINDOW)
    messages = queue.Queue()
    errors = []

    def read_stdout():
        for line in proc.stdout:
            try:
                messages.put(json.loads(line))
            except json.JSONDecodeError:
                pass
        messages.put({"closed": True})

    def read_stderr():
        for line in proc.stderr:
            errors.append(line.strip())

    threading.Thread(target=read_stdout, daemon=True).start()
    threading.Thread(target=read_stderr, daemon=True).start()

    def send(message):
        proc.stdin.write(json.dumps(message) + "\n")
        proc.stdin.flush()

    def request(identifier, method, params):
        send({"jsonrpc": "2.0", "id": identifier, "method": method, "params": params})
        while True:
            try:
                response = messages.get(timeout=args.timeout)
            except queue.Empty:
                raise RuntimeError("MCP timeout: " + "; ".join(errors[-5:]))
            if response.get("closed"):
                raise RuntimeError("MCP exited: " + "; ".join(errors[-5:]))
            if response.get("id") == identifier:
                if "error" in response:
                    raise RuntimeError(json.dumps(response["error"]))
                return response.get("result")

    try:
        request(1, "initialize", {"protocolVersion": "2024-11-05", "capabilities": {},
                                 "clientInfo": {"name": "axiom-local-check", "version": "1.0"}})
        send({"jsonrpc": "2.0", "method": "notifications/initialized"})
        identifier = 2
        if args.connect_dtd_file:
            stored = json.loads(Path(args.connect_dtd_file).read_text(encoding="utf-8"))
            for content in stored.get("content", []):
                if content.get("type") == "text":
                    try:
                        stored = json.loads(content["text"])
                        break
                    except json.JSONDecodeError:
                        continue
            uri = next((value for value in stored.values()
                        if isinstance(value, str) and value.startswith("ws")), None)
            if uri is None:
                text = "\n".join(content.get("text", "") for content in stored.get("content", []))
                match = re.search(r"WS URI:\s*(wss?://\S+)", text)
                if match:
                    uri = match.group(1)
            if uri is None:
                raise RuntimeError("No Flutter DTD is available from the running App Studio project.")
            request(identifier, "tools/call", {"name": "dtd", "arguments": {"command": "connect", "uri": uri}})
            identifier += 1
        params = json.loads(Path(args.params_file).read_text(encoding="utf-8-sig")) if args.params_file else json.loads(args.params)
        result = request(identifier, args.method, params)
        if args.output:
            Path(args.output).write_text(json.dumps(result, ensure_ascii=True), encoding="utf-8")
            print(json.dumps({"saved": args.output, "isError": result.get("isError", False)}))
        else:
            print(json.dumps(result, ensure_ascii=True))
    finally:
        if proc.poll() is None:
            proc.stdin.close()
            try:
                proc.wait(timeout=3)
            except subprocess.TimeoutExpired:
                proc.terminate()
                proc.wait(timeout=5)


if __name__ == "__main__":
    main()
