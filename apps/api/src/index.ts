import { serve } from "@hono/node-server";
import { Hono } from "hono";
import { healthRoute } from "./routes/health";

const app = new Hono().route("/health", healthRoute);

const port = Number(process.env.PORT ?? 3001);
serve({ fetch: app.fetch, port });
console.log(`API on http://localhost:${port}`);
