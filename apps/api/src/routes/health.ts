import { Hono } from "hono";
import { healthResponseSchema } from "@stackbase/shared";

export const healthRoute = new Hono().get("/", (c) => {
  // Valida la salida con el schema compartido: contrato único API/clientes
  const body = healthResponseSchema.parse({ status: "ok", uptime: process.uptime() });
  return c.json(body);
});
