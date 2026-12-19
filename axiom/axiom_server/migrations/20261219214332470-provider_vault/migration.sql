BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_provider_key" (
    "id" bigserial PRIMARY KEY,
    "owner" text NOT NULL,
    "provider" text NOT NULL,
    "encryptedKey" text NOT NULL,
    "updatedAt" timestamp without time zone NOT NULL,
    "selectedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "axiom_provider_key_owner_provider" ON "axiom_provider_key" USING btree ("owner", "provider");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261219214332470-provider_vault', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219214332470-provider_vault', "timestamp" = now();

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
