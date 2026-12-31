<p align="center">
  <picture>
    <source media="(prefers-color-scheme: dark)" srcset="packages/www/public/brand/mark-dark.svg">
    <img src="packages/www/public/brand/mark-light.svg" alt="" width="72">
  </picture>
</p>

<h1 align="center">beloch</h1>

<p align="center">
<a href="https://belochlang.org/">Website</a> ·
<a href="https://belochlang.org/playground/"><b>Playground</b></a> ·
<a href="https://doi.org/10.5281/zenodo.22884252"><img src="https://zenodo.org/badge/DOI/10.5281/zenodo.22884252.svg" alt="DOI" align="absmiddle"></a>
</p>

A folding sequence is usually published as drawings, and the folder works out what each one means. The language beloch writes the sequence down. A program names points and creases of a sheet and folds along them, step by step as a diagram does: fold this corner onto that one, squash this flap, reverse that point.

<table>
<tr>
<td width="55%">

```
paper square
fold (map .a onto .c) as --bd
reverse (map .b onto .c) as --h
reverse (map .d onto .c) as --v
```

Corner `.a` goes onto corner `.c`, which makes a triangle with the crease `--bd`. Then the two sharp corners `.b` and `.d` are pushed in between its layers. The diagram beside it is drawn from the program. The result is the preliminary base, from which the crane and many other models start. The [first page of the guide](https://belochlang.org/guide/first-folds/) builds it up line by line.

</td>
<td width="45%">

<img src="packages/core/tests/cases/bases/preliminary-reverse-yr.svg" alt="The folding diagram beloch draws for this program: one diagonal fold, two inside reverse folds, and the finished preliminary base" width="160">

</td>
</tr>
</table>

What a program means is the sequence of flat folded states it passes through: where each piece of paper lies, and which layer is above which. When a description fits several different states, the program stops with an error. One convention: `map .a onto .c` moves `.a`, the point named first, unless the statement says otherwise.

The states are written to a standard [FOLD](https://github.com/edemaine/fold) file, which other origami software opens as well. The renderer, on the command line and in the browser, draws that file as a crease pattern, as the folded model or as a folding diagram.

## What is behind it

- **A definition.** The [model](https://belochlang.org/model/) states what a folded state is and what each step does to it.
- **Proofs about the definition.** Lean 4 checks that the conditions on layers do not depend on how the paper is cut into faces, that they agree with the published ones, and that a simple fold keeps them ([`packages/model`](packages/model/README.md)). **For researchers:** [the model and its proofs](https://belochlang.org/explanation/model-and-proofs/) lists what is proved, cited or only tested, and how beloch relates to Eos, Flat-Folder and other work.
- **An implementation that is tested and not verified.** The kernel computes coordinates as real algebraic numbers, without rounding. The playground runs a faster kernel in floating-point numbers, which the test suite compares with the exact one.
- **Documentation that runs.** The test suite evaluates every program in the guide and the language reference.

States are flat. Open, curved or partly folded paper is outside the model, so the crane below ends with its wings closed.

> **Note by the author.** The project beloch is a proof of concept for its language design.
> The language specification and the implementation still contain
> inconsistencies, and both may change while I work through them. If you want to
> help, see [CONTRIBUTING.md](CONTRIBUTING.md).

## Quick start

Try it in the browser: open the [playground](https://belochlang.org/playground/).

Or run it locally with [Nix](https://nixos.org/download/):

```sh
printf 'paper square\nfold (map .d onto .b) as --ac\n' > first.bel
nix run github:tophcodes/beloch -- render first.bel first.svg --view folded
```

## The traditional crane

<table>
<tr>
<td width="50%">

```
paper square
fold (map .d onto .b) as --ac
fold (map .a onto .c) as --bd

squash (--ac & --ab onto --bd) as --s1
flip
squash (--ac & --bc onto --bd) as --s2
flip

.o = --ac * --bd
mark (through .c .o) as --mid
.sr = --ab * --s1
.sl = --da * --s1
.br = --bc * --s2
.bl = --cd * --s2

flatten (fan (--s1 & .sr)
             (map .sr onto --mid through .a valley) as .e1)
        (fan (--s1 & .sl)
             (map .sl onto --mid through .a valley) as .e2)
        (staying .o) as --pf
flatten (fan (--s2 & .br)
             (map .br onto --mid through .c valley) as .e3)
        (fan (--s2 & .bl)
             (map .bl onto --mid through .c valley) as .e4)
        (staying .o) as --pb

.ht = free on --[.e2 .a] from .a at 1/3

fold (map --[.e1 .b] onto --mid)
     (moving .e1) (up to #[.e1 .b .o]) as --n1
fold (map --[.e2 .d] onto --mid)
     (moving .e2) (up to #[.e2 .d .o]) as --n2
fold (map --[.e3 .b] onto --mid)
     (moving .e3) (up to #[.e3 .b .o]) (mountain) as --n3
fold (map --[.e4 .d] onto --mid)
     (moving .e4) (up to #[.e4 .d .o]) (mountain) as --n4

.pn = free on --n1 & .b & #[.sr .b] from .b at 1/4
.pn3 = free on --n3 & .b & #[.br .b] from .b at 1/4
reverse (perp --n1 through .sr) (moving .b)
        (--n1 & .pn mountain)
        (--n3 & .pn3 mountain) as --neck

.pt = free on --n2 & .d & #[.sl .d] from .d at 1/4
.pt4 = free on --n4 & .d & #[.bl .d] from .d at 1/4
reverse (perp --n2 through .sr) (moving .d)
        (--n2 & .pt mountain)
        (--n4 & .pt4 mountain) as --tail

.hp = free on --bd & .b from .b at 1/4
reverse (through .hp .ht) (moving .b) as --head

@orient .o .c up
```

</td>
<td width="50%">

<img src="examples/crane-folded.svg" alt="The crane, folded" width="360">

<img src="examples/crane-cp.svg" alt="The crane's crease pattern" width="360">

</td>
</tr>
</table>

[How to read the crane](https://belochlang.org/guide/reading-the-crane/) walks through this program step by step.

## Citing

```bibtex
@software{muehl_beloch,
  author  = {M{\"u}hl, Christopher},
  title   = {Beloch: origami folding sequences as programs},
  year    = {2026},
  doi     = {10.5281/zenodo.22884252},
  url     = {https://github.com/tophcodes/beloch}
}
```

## Name

The project is named after [Margherita Piazzolla Beloch][mpb], whose 1936 work
showed that folding solves general cubic equations. Axiom 7 is the Beloch
fold.

[mpb]: https://en.wikipedia.org/wiki/Margherita_Piazzola_Beloch

Licensed MIT ([`LICENSE.md`](LICENSE.md)).
