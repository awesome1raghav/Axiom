BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_inspection" (
    "id" bigserial PRIMARY KEY,
    "owner" text NOT NULL,
    "sessionKey" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL,
    "version" bigint NOT NULL,
    "contentJson" text NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_inspection_key" ON "axiom_inspection" USING btree ("sessionKey");
CREATE INDEX "axiom_inspection_owner_updated" ON "axiom_inspection" USING btree ("owner", "updatedAt");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261219114354232', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219114354232', "timestamp" = now();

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
