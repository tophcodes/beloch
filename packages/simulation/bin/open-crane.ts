// Opens the crane and draws it beside its flat state.
//
//   beloch fold examples/crane.bel > crane.fold
//   bun packages/simulation/bin/open-crane.ts crane.fold out.png [options]
//
// The options are the numbers of `CraneOptions` by name (--pressure 1500), --free c7,c8 for the creases that give way,
// --hold, --dt and --iters of the solver, --view YAW,PITCH in radians, --paper with a name from
// `src/pattern.ts`, and --state FILE. The state file keeps the
// opened crane: when it exists, the program draws it again without a new simulation, for example from another side.
import { parseArgs } from "node:util";
import {
  CRANE,
  craneStep,
  draw,
  load,
  openCrane,
  png,
  row,
  PAPERS,
  Solver,
  trim,
} from "../src/index";
import type { CraneOptions, Measure } from "../src/index";

const NUMBERS = Object.keys(CRANE).filter((k) => k !== "solver"),
  SOLVER = ["hold", "dt", "iters"],
  text = { type: "string" } as const;
const { values, positionals } = parseArgs({
  allowPositionals: true,
  options: Object.fromEntries(
    [...NUMBERS, ...SOLVER, "free", "view", "state", "paper"].map((k) => [k, text]),
  ),
});
const [input, output] = positionals;
if (!input || !output) {
  console.error(
    "usage: open-crane.ts crane.fold out.png [--pressure N] [--view YAW,PITCH] [--state FILE]",
  );
  process.exit(2);
}
const numbers = (names: string[]) =>
  Object.fromEntries(
    names.flatMap((k) => {
      if (values[k] === undefined) return [];
      const n = Number(values[k]);
      if (!Number.isFinite(n)) throw new Error(`--${k} takes a number`);
      return [[k, n]];
    }),
  );
const options: Partial<CraneOptions> = {
    ...numbers(NUMBERS),
    ...(values.free && { free: values.free.split(",") }),
    solver: numbers(SOLVER),
  },
  [yaw, pitch] = (values.view ?? "2.3,0.4").split(",").map(Number) as [number, number],
  fold = await load(input);

const say = (label: string, m: Measure) =>
  console.log(
    `${label.padEnd(8)} body ${m.width.toFixed(3)} wide; crossed deeper than 0.001: ` +
      `${m.vertices.bad} of ${m.vertices.pairs} vertices, ${m.edges.bad} of ${m.edges.pairs} edge pairs, ` +
      `deepest ${Math.max(m.vertices.deep, m.edges.deep).toFixed(4)}; ` +
      `stretch ${(100 * m.stretch.median).toFixed(2)} % median, ${(100 * m.stretch.most).toFixed(1)} % most`,
  );

type State = { density: number; flat: number[]; open: number[]; up: [number, number] };
let state: State, solver: Solver;
if (values.state && (await Bun.file(values.state).exists())) {
  state = await Bun.file(values.state).json();
  solver = new Solver(craneStep(fold, state.density), fold);
} else {
  const run = openCrane(fold, options);
  say("start", run.start);
  say("settled", run.settled);
  say("opened", run.end);
  console.log(
    "creases opened by, in degrees: " +
      [...run.creases].map(([n, a]) => `${n} ${a.toFixed(0)}`).join(", "),
  );
  solver = run.solver;
  state = {
    density: options.density ?? CRANE.density,
    flat: [...run.flat],
    open: [...run.open],
    up: run.up,
  };
  if (values.state) await Bun.write(values.state, JSON.stringify(state));
}
const paper = PAPERS[values.paper ?? "white"];
if (!paper) throw new Error(`--paper takes one of ${Object.keys(PAPERS).join(", ")}`);
const view = { yaw, pitch, up: state.up, paper };
await Bun.write(
  output,
  png(
    row([
      trim(draw(solver, Float64Array.from(state.flat), { ...view, floor: false })),
      trim(draw(solver, Float64Array.from(state.open), { ...view, floor: true })),
    ]),
  ),
);
