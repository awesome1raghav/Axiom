BEGIN;

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_equipment" (
    "id" bigserial PRIMARY KEY,
    "labelCode" text NOT NULL,
    "name" text NOT NULL,
    "referenceId" text NOT NULL,
    "revision" text,
    "serial" text,
    "source" text NOT NULL,
    "isDemo" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_equipment_label" ON "axiom_equipment" USING btree ("labelCode");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_product" (
    "id" bigserial PRIMARY KEY,
    "gtin" text NOT NULL,
    "name" text NOT NULL,
    "brand" text,
    "category" text NOT NULL,
    "source" text NOT NULL,
    "isDemo" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_product_gtin" ON "axiom_product" USING btree ("gtin");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_product_lot" (
    "id" bigserial PRIMARY KEY,
    "gtin" text NOT NULL,
    "lotCode" text NOT NULL,
    "expiryDate" text,
    "bestBeforeDate" text,
    "source" text NOT NULL,
    "isDemo" boolean NOT NULL
);

-- Indexes
CREATE UNIQUE INDEX "axiom_product_lot_gtin_lot" ON "axiom_product_lot" USING btree ("gtin", "lotCode");

--
-- ACTION CREATE TABLE
--
CREATE TABLE "axiom_scan_observation" (
    "id" bigserial PRIMARY KEY,
    "owner" text NOT NULL,
    "requestId" text NOT NULL,
    "rawPayload" text NOT NULL,
    "format" text NOT NULL,
    "classification" text NOT NULL,
    "gtin" text,
    "lotCode" text,
    "expiryDate" text,
    "bestBeforeDate" text,
    "productId" bigint,
    "lotId" bigint,
    "equipmentId" bigint,
    "status" text NOT NULL,
    "scannedAt" timestamp without time zone NOT NULL,
    "receivedAt" timestamp without time zone NOT NULL,
    "confirmedAt" timestamp without time zone
);

-- Indexes
CREATE UNIQUE INDEX "axiom_scan_observation_owner_request" ON "axiom_scan_observation" USING btree ("owner", "requestId");
CREATE INDEX "axiom_scan_observation_owner" ON "axiom_scan_observation" USING btree ("owner", "receivedAt");


--
-- MIGRATION VERSION FOR axiom
--
INSERT INTO "serverpod_migrations" ("module", "version", "timestamp")
    VALUES ('axiom', '20261219220806248-scan_registry', now())
    ON CONFLICT ("module")
    DO UPDATE SET "version" = '20261219220806248-scan_registry', "timestamp" = now();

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
