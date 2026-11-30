-- CreateTable
CREATE TABLE "Room" (
    "id" UUID NOT NULL,
    "ownerId" UUID NOT NULL,
    "squadId" UUID,
    "title" TEXT NOT NULL,
    "maxPeople" INTEGER NOT NULL DEFAULT 6,
    "inviteCode" TEXT,
    "status" TEXT NOT NULL DEFAULT 'open',
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "endsAt" TIMESTAMP(3) NOT NULL,
    "closedAt" TIMESTAMP(3),
    "closedBy" TEXT,

    CONSTRAINT "Room_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "RoomPeer" (
    "roomId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "joinedAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "lastSeenAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "leftAt" TIMESTAMP(3),
    "removed" BOOLEAN NOT NULL DEFAULT false,

    CONSTRAINT "RoomPeer_pkey" PRIMARY KEY ("roomId","userId")
);

-- CreateTable
CREATE TABLE "RoomSignal" (
    "id" UUID NOT NULL,
    "roomId" UUID NOT NULL,
    "fromUserId" UUID NOT NULL,
    "toUserId" UUID NOT NULL,
    "kind" TEXT NOT NULL,
    "payload" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "consumedAt" TIMESTAMP(3),

    CONSTRAINT "RoomSignal_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "CalendarFeed" (
    "userId" UUID NOT NULL,
    "tokenHash" TEXT NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "CalendarFeed_pkey" PRIMARY KEY ("userId")
);

-- CreateIndex
CREATE UNIQUE INDEX "Room_inviteCode_key" ON "Room"("inviteCode");

-- CreateIndex
CREATE INDEX "Room_status_endsAt_idx" ON "Room"("status", "endsAt");

-- CreateIndex
CREATE INDEX "Room_squadId_status_idx" ON "Room"("squadId", "status");

-- CreateIndex
CREATE INDEX "RoomPeer_userId_leftAt_idx" ON "RoomPeer"("userId", "leftAt");

-- CreateIndex
CREATE INDEX "RoomSignal_roomId_toUserId_createdAt_idx" ON "RoomSignal"("roomId", "toUserId", "createdAt");

-- CreateIndex
CREATE INDEX "RoomSignal_roomId_fromUserId_createdAt_idx" ON "RoomSignal"("roomId", "fromUserId", "createdAt");

-- CreateIndex
CREATE INDEX "RoomSignal_createdAt_idx" ON "RoomSignal"("createdAt");

-- CreateIndex
CREATE UNIQUE INDEX "CalendarFeed_tokenHash_key" ON "CalendarFeed"("tokenHash");

