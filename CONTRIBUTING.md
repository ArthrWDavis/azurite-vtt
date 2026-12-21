# Contribution Guidelines

Thank you for your interest in contributing to this project! Included in this file is a project-specific style guide.
This file will be updated with more information when applicable.

## Branches

### `main` vs. `bentrow`

The `bentrow` branch is the currently released branch, and is being actively maintained. This branch will NOT be merged with `main`, as a full re-write of the program is planned to improve Azurite's foundation, address the underlying issues, and prepare the program for future features and development. [A roadmap has been posted](https://github.com/AzuriteVTT/azurite-vtt/?tab=roadmap-ov-file) that lists out what this rewrite will contain. While this version is being built, the `bentrow` branch will be the one that is maintained, but no new features are planned.

### Branches Breakdown

This section will be updated if new branches are created to explain their purpose:

- [`main`](https://github.com/AzuriteVTT/azurite-vtt/tree/main): The primary production branch of Azurite. Currently unfinished.
- [`bentrow`](https://github.com/AzuriteVTT/azurite-vtt/tree/bentrow): The actively maintained Release branch of Azurite. Will be deprecated once the full version of Azurite is production-ready.
- [`feat/chisel`](https://github.com/AzuriteVTT/azurite-vtt/tree/feat/chisel_script): An experimental branch for designing the custom scripting language for Azurite's Facets system.

## AI Policy

Entirely AI-Generated code is NOT allowed in this project. All commits must be primarily authored by humans.

## Style

You must comment all code you contribute! This project uses static typing for all variables (Variant if dynamic) and tabs (4 spaces) for indents.
Please use the following style guide, and defer to the official [GDScript style guide](https://docs.godotengine.org/en/stable/tutorials/scripting/gdscript/gdscript_styleguide.html) for anything not covered here:

```godot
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
