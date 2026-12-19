import 'dart:js_interop';

import 'package:web/web.dart' as web;

const bool canGrab = true;
web.HTMLVideoElement? _previousCamera;
double? _previousCameraTime;

Future<String?> grabPreviewFrame({
  required int maxWidth,
  required double quality,
}) async {
  final video = _findLiveVideo(web.document);
  if (video == null) return null;
  final time = video.currentTime;
  if (identical(video, _previousCamera) && time == _previousCameraTime)
    return null;
  _previousCamera = video;
  _previousCameraTime = time;
  return grabFromVideo(video, maxWidth: maxWidth, quality: quality);
}

/// One JPEG of a playing video element, scaled to at most [maxWidth].
String? grabFromVideo(
  web.HTMLVideoElement video, {
  required int maxWidth,
  required double quality,
}) {
  final width = video.videoWidth;
  final height = video.videoHeight;
  if (width == 0 ||
      height == 0 ||
      video.ended ||
      video.paused ||
      video.readyState < 2)
    return null;

  final scale = width > maxWidth ? maxWidth / width : 1.0;
  final canvas = web.HTMLCanvasElement()
    ..width = (width * scale).round()
    ..height = (height * scale).round();
  final context = canvas.getContext('2d') as web.CanvasRenderingContext2D?;
  if (context == null) return null;
  context.drawImage(video, 0, 0, canvas.width, canvas.height);
  final url = canvas.toDataURL('image/jpeg', quality.toJS);
  final comma = url.indexOf(',');
  return comma < 0 ? null : url.substring(comma + 1);
}

/// Flutter places platform views in the page, sometimes under a shadow
/// root, so look through those too. Only a playing video counts.
web.HTMLVideoElement? _findLiveVideo(web.Node root, [int depth = 0]) {
  if (depth > 4) return null;
  final videos = _query(root, 'video');
  for (var i = 0; i < videos.length; i++) {
    final node = videos.item(i);
    if (node == null || !node.isA<web.HTMLVideoElement>()) continue;
    final video = node as web.HTMLVideoElement;
    if (video.videoWidth > 0 && !video.paused) return video;
  }
  final hosts = _query(root, '*');
  for (var i = 0; i < hosts.length; i++) {
    final node = hosts.item(i);
    if (node == null || !node.isA<web.Element>()) continue;
    final shadow = (node as web.Element).shadowRoot;
    if (shadow == null) continue;
    final found = _findLiveVideo(shadow, depth + 1);
    if (found != null) return found;
  }
  return null;
}

web.NodeList _query(web.Node root, String selector) => root.isA<web.Document>()
    ? (root as web.Document).querySelectorAll(selector)
    : (root as web.DocumentFragment).querySelectorAll(selector);
