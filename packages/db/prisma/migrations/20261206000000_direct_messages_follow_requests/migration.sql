-- CreateTable
CREATE TABLE "DirectChat" (
    "id" UUID NOT NULL,
    "userLow" UUID NOT NULL,
    "userHigh" UUID NOT NULL,
    "disappearSeconds" INTEGER NOT NULL DEFAULT 604800,
    "lastMessageAt" TIMESTAMP(3),
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "DirectChat_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "DirectChatMember" (
    "chatId" UUID NOT NULL,
    "userId" UUID NOT NULL,
    "mutedAt" TIMESTAMP(3),
    "clearedAt" TIMESTAMP(3),
    "lastReadAt" TIMESTAMP(3),

    CONSTRAINT "DirectChatMember_pkey" PRIMARY KEY ("chatId","userId")
);

-- CreateTable
CREATE TABLE "DirectMessage" (
    "id" UUID NOT NULL,
    "chatId" UUID NOT NULL,
    "senderId" UUID NOT NULL,
    "ciphertext" BYTEA NOT NULL,
    "nonce" BYTEA NOT NULL,
    "keyVersion" INTEGER NOT NULL DEFAULT 1,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,
    "expiresAt" TIMESTAMP(3),
    "hiddenAt" TIMESTAMP(3),

    CONSTRAINT "DirectMessage_pkey" PRIMARY KEY ("id")
);

-- CreateTable
CREATE TABLE "UserSocial" (
    "userId" UUID NOT NULL,
    "bio" TEXT NOT NULL DEFAULT '',
    "isPrivate" BOOLEAN NOT NULL DEFAULT false,
    "allowDmFromAnyone" BOOLEAN NOT NULL DEFAULT false,
    "updatedAt" TIMESTAMP(3) NOT NULL,

    CONSTRAINT "UserSocial_pkey" PRIMARY KEY ("userId")
);

-- CreateTable
CREATE TABLE "FollowRequest" (
    "requesterId" UUID NOT NULL,
    "targetId" UUID NOT NULL,
    "createdAt" TIMESTAMP(3) NOT NULL DEFAULT CURRENT_TIMESTAMP,

    CONSTRAINT "FollowRequest_pkey" PRIMARY KEY ("requesterId","targetId")
);

-- CreateIndex
CREATE INDEX "DirectChat_userHigh_idx" ON "DirectChat"("userHigh");

-- CreateIndex
CREATE UNIQUE INDEX "DirectChat_userLow_userHigh_key" ON "DirectChat"("userLow", "userHigh");

-- CreateIndex
CREATE INDEX "DirectChatMember_userId_idx" ON "DirectChatMember"("userId");

-- CreateIndex
CREATE INDEX "DirectMessage_chatId_createdAt_idx" ON "DirectMessage"("chatId", "createdAt");

-- CreateIndex
CREATE INDEX "DirectMessage_expiresAt_idx" ON "DirectMessage"("expiresAt");

-- CreateIndex
CREATE INDEX "FollowRequest_targetId_createdAt_idx" ON "FollowRequest"("targetId", "createdAt");

-- Same lock-down as the rest of the schema (infra/supabase/sql/012): RLS on, no policies.
ALTER TABLE "DirectChat" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DirectChatMember" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "DirectMessage" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "UserSocial" ENABLE ROW LEVEL SECURITY;
ALTER TABLE "FollowRequest" ENABLE ROW LEVEL SECURITY;
