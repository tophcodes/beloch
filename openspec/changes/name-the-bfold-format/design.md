## Context

A person and a program both have to recognize the file, and a person has to
be able to read it without the program beside it.

## Decisions

### The name stands in a description, the version in a field

`file_description` is a field FOLD defines, so other tools may show it.
`beloch:bfold` is an integer a reader compares.

Rejected alternatives:

- A file ending of its own, `.bfold`: tools that read FOLD would no longer
  offer to open the file.
- A custom class in `file_classes`: a class holds no version.
- The version of Beloch in `file_creator`: it rises with releases that leave
  the format alone.

### The program is an object from file name to text

Every span begins with the file name, so the text is found by it. A program
of several files fits later without a new field.

Rejected alternative:

- One string: it leaves open which file a span points into once there are two.

### Statements carry their text, edges do not

The text of a statement makes the list of steps readable in the opened file.
An edge repeats in every frame, and its text would repeat with it.

### The fields divide into parts, and the file names the ones it has

A part holds fields that are of use only together. A reader that misses one
can say so by name. Every part but the program itself points at the
statements, so it brings `steps` with it, and no file holds an index into a
list it lacks. The default writes everything, as before.

Rejected alternatives:

- Every field by its own name: most mixes would hold indices into nothing.
- Mixes alone, without parts: an editor that needs one part more would have to
  take the full file.

### A plain file is no bfold file

Without Beloch's fields there is nothing for `beloch:bfold` to describe. The
design and the sources go into `file_description` then, because FOLD has no
field for them and the credits must survive.

### A span names the file without its folders

The file is passed on, and the folders of its author are not part of it.

### `--emit` lists what is written

A list says what the file holds.

Rejected alternative:

- A switch per field, `--no-source` and `--no-text`: each later field would
  need another switch.
