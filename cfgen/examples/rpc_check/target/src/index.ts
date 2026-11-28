// A Worker written in TypeScript, whose entrypoint's methods are called
// from OCaml through a service binding with typed RPC (see ../worker.ml).
import { WorkerEntrypoint } from "cloudflare:workers";
import type { Colour } from "./types";

/** A point in the plane. */
export interface Point {
  x: number;
  y: number;
  /** An optional name. */
  label?: string;
}

export type Shape = { kind: "circle"; radius: number } | { kind: "square"; side: number };

/** A small calculator. */
export default class Calc extends WorkerEntrypoint {
  /** The sum of two numbers (return type inferred). */
  add(a: number, b: number) {
    return a + b;
  }

  /** A greeting, politer if asked. */
  async greet(name: string, polite?: boolean) {
    return (polite ? "Good day, " : "Hi, ") + name;
  }

  /** The middle of two points. */
  midpoint(p: Point, q: Point): Point {
    return { x: (p.x + q.x) / 2, y: (p.y + q.y) / 2, label: "middle" };
  }

  /** The area of a shape (a tagged union). */
  area(s: Shape): number {
    return s.kind === "circle" ? Math.PI * s.radius ** 2 : s.side ** 2;
  }

  /** Words of a sentence (an inferred array). */
  words(sentence: string) {
    return sentence.split(" ").filter((w) => w !== "");
  }

  /** The CSS hex notation of a colour (a type from another module). */
  hex(c: Colour) {
    const h = (n: number) => n.toString(16).padStart(2, "0");
    return "#" + h(c.r) + h(c.g) + h(c.b);
  }

  /** Always fails. */
  fail(message: string): never {
    throw new Error(message);
  }

  /** Not an RPC method (private). */
  private secret() {
    return 42;
  }

  fetch() {
    return new Response("Calc: call my methods through RPC\n");
  }
}
