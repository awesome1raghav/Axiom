BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_reconstruction_job" (
    "id" bigserial PRIMARY KEY,
    "owner" text NOT NULL,
    "sessionKey" text NOT NULL,
    "requestId" text NOT NULL,
    "workerId" text NOT NULL,
    "inputDigest" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "status" text NOT NULL,
    "message" text NOT NULL,
    "modelPath" text,
    "triangles" bigint
);

-- Indexes
CREATE UNIQUE INDEX "axiom_reconstruction_request" ON "axiom_reconstruction_job" USING btree ("owner", "requestId");
CREATE INDEX "axiom_reconstruction_session" ON "axiom_reconstruction_job" USING btree ("owner", "sessionKey");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261220003403238-local_reconstruction', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261220003403238-local_reconstruction', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod', '20261016112037532', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112037532', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_idp
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_idp', '20261125164232178', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261125164232178', "timestamp" = now();

--
-- MIGRATION VERSION FOR serverpod_auth_core
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('serverpod_auth_core', '20261016112140362', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261016112140362', "timestamp" = now();


COMMIT;
