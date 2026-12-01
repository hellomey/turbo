import { createHash } from "node:crypto";

/** Cloudinary signed uploads for Desk artwork. The API secret never leaves the server; Desk gets one signed ticket. */
export interface CloudinaryAccount {
  cloudName: string;
  apiKey: string;
  apiSecret: string;
}

/** Parses cloudinary://KEY:SECRET@CLOUD. Returns null when it is missing or malformed. */
export function cloudinaryFrom(env: { CLOUDINARY_URL?: string | undefined }): CloudinaryAccount | null {
  const m = /^cloudinary:\/\/([0-9]+):([^@\s]+)@([A-Za-z0-9_-]+)$/.exec(env.CLOUDINARY_URL ?? "");
  return m ? { apiKey: m[1] as string, apiSecret: m[2] as string, cloudName: m[3] as string } : null;
}

export const ARTWORK_MAX_BYTES = 1_500_000;

/** One signed upload: image only, JPEG, PNG or WebP, saved as heymey/cosmetics/<key>. */
export function artworkTicket(account: CloudinaryAccount, key: string, nowSeconds: number) {
  const params: Record<string, string> = {
    allowed_formats: "jpg,png,webp",
    folder: "heymey/cosmetics",
    overwrite: "true",
    public_id: key,
    timestamp: String(nowSeconds),
  };
  const toSign = Object.keys(params)
    .sort()
    .map((k) => `${k}=${params[k]}`)
    .join("&");
  const signature = createHash("sha1").update(toSign + account.apiSecret).digest("hex");
  return {
    uploadUrl: `https://api.cloudinary.com/v1_1/${account.cloudName}/image/upload`,
    fields: { ...params, api_key: account.apiKey, signature },
    maxBytes: ARTWORK_MAX_BYTES,
  };
}
