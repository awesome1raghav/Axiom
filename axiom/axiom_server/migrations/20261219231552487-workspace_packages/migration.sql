BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_package_observation" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "packageId" text NOT NULL,
    "authorId" text NOT NULL,
    "capturedAt" timestamp without time zone NOT NULL,
    "receivedAt" timestamp without time zone NOT NULL,
    "rawBarcode" text,
    "barcodeFormat" text,
    "gtin" text,
    "lotCode" text,
    "lotId" bigint,
    "productName" text,
    "barcodeDate" text,
    "printedText" text,
    "sourceType" text NOT NULL,
    "ocrEngine" text,
    "candidates" json NOT NULL,
    "candidateDate" text,
    "candidateKind" text,
    "candidatePrecision" text,
    "issues" json NOT NULL,
    "status" text NOT NULL,
    "confirmedDate" text,
    "confirmedKind" text,
    "confirmedPrecision" text,
    "reviewedBy" text,
    "reviewedAt" timestamp without time zone,
    "version" bigint NOT NULL,
    "cropPath" text,
    "cropMime" text
);

-- Indexes
CREATE UNIQUE INDEX "axiom_package_obs_unique" ON "axiom_package_observation" USING btree ("workspaceId", "packageId");
CREATE INDEX "axiom_package_obs_workspace" ON "axiom_package_observation" USING btree ("workspaceId", "capturedAt");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_workspace" (
    "id" bigserial PRIMARY KEY,
    "name" text NOT NULL,
    "ownerId" text NOT NULL,
    "createdAt" timestamp without time zone NOT NULL
);

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_workspace_invite" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "codeHash" text NOT NULL,
    "createdBy" text NOT NULL,
    "expiresAt" timestamp without time zone NOT NULL,
    "usedBy" text,
    "usedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "axiom_workspace_invite_hash" ON "axiom_workspace_invite" USING btree ("codeHash");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_workspace_member" (
    "id" bigserial PRIMARY KEY,
    "workspaceId" bigint NOT NULL,
    "userId" text NOT NULL,
    "role" text NOT NULL,
    "joinedAt" timestamp without time zone NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_workspace_member_unique" ON "axiom_workspace_member" USING btree ("workspaceId", "userId");
CREATE INDEX "axiom_workspace_member_user" ON "axiom_workspace_member" USING btree ("userId");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261219231552487-workspace_packages', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219231552487-workspace_packages', "timestamp" = now();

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
