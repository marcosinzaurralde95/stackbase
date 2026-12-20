import path from "node:path";
import type { NextConfig } from "next";

const nextConfig: NextConfig = {
  // Pin turbopack root to the monorepo root (where pnpm-lock.yaml lives):
  // prevents Next 16 from picking up stray pnpm-workspace.yaml files above it.
  turbopack: {
    root: path.join(__dirname, "../.."),
    rules: {
      "*.css": {
        loaders: ["@tailwindcss/turbopack"],
        as: "*.css",
      },
    },
  },
  cacheComponents: true,
  partialPrefetching: true,
};

export default nextConfig;
