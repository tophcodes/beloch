## ADDED Requirements

### Requirement: A definition takes a letter as a bare name
A parameter of a definition written as a bare name SHALL be a letter. In the body the name SHALL stand where a letter stands beside a ray of `flatten` or a hinge of `reverse`, and SHALL mean the letter of the argument. A bare name in such a place that is no letter parameter of the body SHALL fail with `` `<name>` is no letter ``. The language reference SHALL state that the syntax of parameters and arguments is subject to change.

#### Scenario: One definition, two letters
- **WHEN** a program defines `def zigzag(--h --v --l --r .s k)` with the ray items `(--h & --l k)` and `(--h & --r k)` in its body, and applies it to `--h1` with `mountain` and to `--h2` with `valley`
- **THEN** `--h1` is a mountain crease and `--h2` is a valley crease

#### Scenario: A name that is no letter
- **WHEN** a program outside a definition writes `flatten (--ac k) (staying .b)`
- **THEN** evaluation fails with `` `k` is no letter ``

### Requirement: The argument of a letter parameter is a letter
The argument of a letter parameter SHALL be `mountain`, `valley` or a letter parameter of the body the application stands in. Another argument SHALL fail with `parameter <name> of <def> needs mountain or valley`.

#### Scenario: A letter passed on
- **WHEN** a body with the letter parameter `k` applies another definition with `k` as its argument
- **THEN** the inner body folds with the letter the outer application was given

#### Scenario: A point where a letter is wanted
- **WHEN** a definition `def crimp(--l .s k)` is applied as `apply crimp(--ac .a .b)`
- **THEN** evaluation fails with `parameter k of crimp needs mountain or valley`
