# Dependency updates with Renovate

Opinionated Renovate config template for Drupal projects. `ddev add-on get` copies
`renovate.json` to the project root, as long as the file there is missing or still
carries `#ddev-generated`. Once a project edits it and drops the marker, the add-on
leaves it alone. Anything needing human judgement is deliberately left out.

<!-- #ddev-generated -->
