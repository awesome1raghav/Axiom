BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_access_request" (
    "id" bigserial PRIMARY KEY,
    "email" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_access_request_email" ON "axiom_access_request" USING btree ("email");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_motion_run" (
    "id" bigserial PRIMARY KEY,
    "owner" text NOT NULL,
    "targets" json NOT NULL,
    "startedAt" timestamp without time zone NOT NULL,
    "completedAt" timestamp without time zone,
    "points" bigint
);

-- Indexes
CREATE INDEX "axiom_motion_run_rank" ON "axiom_motion_run" USING btree ("points", "completedAt");
CREATE INDEX "axiom_motion_run_owner" ON "axiom_motion_run" USING btree ("owner", "startedAt");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261219080431595', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219080431595', "timestamp" = now();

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
