# Contribution Guidelines
Thank you for your interest in contributing to this project! Included in this file is a project-specific style guide.
This file will be updated with more information when applicable.

## AI Policy
Entirely AI-Generated code is NOT allowed in this project. All commits must be primarily authored by humans.

## Style
Please comment all code you contribute! This project uses static typing for all variables (Variant if dynamic) and tabs (4 spaces) for indents.
Please use the following style guide, and defer to the official [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) for anything not covered here:
```
### Authored by Class Author, Edits by Contributors
### Class description
class_name PascalCase extends Parent

signal signal_name(parameter: type) ## Signal description

## Enum description
enum PascalCase {
  ONE,
  TWO,
  THREE,
}

## Field Header
var var_name: type # in-line description and default values are optional


## Function header with brief description (return type not necessary for void functions)
func foo() -> type:
  ## body comments for blocks
  var_name.function() # in-line comments for line

  return var_name # description of result
```
