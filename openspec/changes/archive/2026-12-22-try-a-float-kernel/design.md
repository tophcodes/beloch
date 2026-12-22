## Context

Folding puts points on lines on purpose, so a third of the crane's sign
tests come out at zero. Doubles need a tolerance for those. It has to lie
above the rounding error and below the smallest difference a program means.
On a sheet of side 1, the rounding error over the programs of the repository
stays below 1e-11 and the smallest nonzero difference above 1e-6.

## Decisions

- **An absolute tolerance of 1e-9, and an error from there to 1e-8.** Crane,
  frog and cicada fold to the same states with every tolerance tried from
  1e-12 to 1e-5.
- **One size for every sheet.** On a sheet of side 150 the products in the
  kernel grow with the square of the side and more, and the crane failed with
  an absolute tolerance. Dividing by a power of two loses no digit.
- **Two builds of one set of sources.** The builds differ in the module
  `Num` alone, so a rule of folding cannot differ between them.

## Rejected

- Doubles as the default: no program with more than 208 faces has been
  compared.
- Float intervals in front of the exact kernel: 1.7 times faster on the
  crane, since an interval never decides a zero.
- A tolerance relative to the size of each number: the difference of two
  close numbers loses the size it came from.
