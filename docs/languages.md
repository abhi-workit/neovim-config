# Languages

Every language gets treesitter highlighting, indentation, folding and text objects. Most also get a language
server (completion, go-to-definition, diagnostics, rename, code actions), a formatter (runs on save) and,
where it helps, a linter and a debugger.

Mason installs everything into `~/.local/share/nvim/mason/` and puts it on Neovim's PATH, so nothing is
installed system-wide. To see what's attached to the current file, look at the statusline or run `:checkhealth vim.lsp`.

## Web

| Language | Language server | Formatter | Linter | Debugger |
|---|---|---|---|---|
| TypeScript / JavaScript / JSX / TSX | `vtsls` (with inlay hints) | prettierd → prettier | ESLint server (when the project has an ESLint config) | js-debug (Node, Chrome) |
| Vue | `vue_ls` + `vtsls` (Vue TS plugin) | prettierd | ESLint | js-debug |
| HTML | `html`, `emmet_language_server` | prettierd | – | – |
| CSS / SCSS / Less | `cssls` | prettierd | – | – |
| Tailwind CSS | `tailwindcss`: only starts when a `tailwind.config.*` exists or `package.json` lists `tailwindcss` | – | – | – |
| JSON / JSONC | `jsonls` with [SchemaStore](https://www.schemastore.org) schemas (package.json, tsconfig, …) | prettierd | schema validation | – |
| Svelte, Astro, GraphQL, Handlebars | highlighting only | prettierd (with the project's prettier plugins) | – | – |

## Backend

| Language | Language server | Formatter | Linter | Debugger |
|---|---|---|---|---|
| Python | `basedpyright` (types, hover) + `ruff` (lint, quick fixes) | `ruff` (organize imports + format) | ruff | debugpy |
| C / C++ | `clangd` (with clang-tidy, background index) | clangd (uses `.clang-format`) | clang-tidy | codelldb |
| Lua | `lua_ls` (knows the Neovim API) | stylua | lua_ls | – |
| Java | `jdtls` (only when `java` is installed; needs Java 21+) | jdtls | jdtls | – |
| Go | `gopls` (only when `go` is installed) | goimports + gofumpt | gopls + staticcheck | delve |
| Rust | `rust-analyzer` (only when `cargo` is installed) | rustfmt | clippy | codelldb |
| PHP | `intelephense` (only when `php` is installed) | intelephense | intelephense | – |
| SQL | `sqls` (only when `go` is installed) | – | – | – |

## DevOps & config

| Language / file | Language server | Formatter | Linter | Debugger |
|---|---|---|---|---|
| Bash / sh / zsh | `bashls` | shfmt (2-space indent) | shellcheck (through bashls) | bashdb |
| Dockerfile | `dockerls` | – | hadolint | – |
| docker-compose | `docker_compose_language_service` + `yamlls` | prettierd | schema validation | – |
| YAML (Kubernetes, CI, …) | `yamlls` with SchemaStore schemas | prettierd | schema validation | – |
| GitHub Actions (`.github/workflows/*.yml`) | `yamlls` (workflow schema) | prettierd | actionlint | – |
| Helm charts | `helm_ls` (uses yamlls for values) | – | `helm lint` via helm_ls (needs `helm` installed) | – |
| Terraform / HCL | `terraformls` | `terraform fmt` (needs `terraform` installed), otherwise terraformls | tflint | – |
| Ansible | `ansiblels` (full checks need `ansible`/`ansible-lint` installed) | prettierd | ansiblels | – |
| TOML | `taplo` | taplo | taplo | – |
| Markdown | `marksman` (links, headings) | prettierd | – | – |
| Makefile, nginx, ini, ssh config, git files, XML, CMake, Groovy/Jenkinsfile, Jinja, Go templates | highlighting only | – | – | – |

Files with no formatter configured get trailing whitespace trimmed on save, or the language server
formats them if it can.

## How DevOps files are detected

Some file types can't be recognized from the extension alone, so `lua/config/options.lua` adds these rules:

| File | Detected as | Rule |
|---|---|---|
| `docker-compose.yml`, `compose.yaml` (`.yml`/`.yaml`) | `yaml.docker-compose` | file name |
| `templates/*.yaml`, `templates/*.yml` | `helm` | only when a `Chart.yaml` exists above the folder |
| `templates/*.tpl`, `helmfile*.yaml` | `helm` | path pattern |
| `playbooks/*.yml`, `roles/*/tasks/*.yml`, `roles/*/handlers/*.yml` | `yaml.ansible` | path pattern |
| `.github/workflows/*.yml` | `yaml` + actionlint | path checked by the linter |
| `Dockerfile.*`, `*.Dockerfile` | `dockerfile` | name pattern |
| `.env`, `.env.*` | `sh` | name |
| `*.tf`, `*.tfvars` | `terraform` | extension |
| `Jenkinsfile` | `groovy` | name |

If a file isn't recognized the way you want, run `:set filetype?` to check, and see
[customization.md](customization.md#add-filetype-detection) to add a rule.

## Syntax parsers

About 60 parsers are installed up front (in `lua/plugins/treesitter.lua`):

> bash, c, cpp, cmake, comment, css, diff, dockerfile, git_config, git_rebase, gitattributes, gitcommit,
> gitignore, go, gomod, gosum, gowork, gotmpl, graphql, groovy, hcl, helm, html, http, ini, java,
> javascript, jinja, jsdoc, json, json5, lua, luadoc, make, markdown, markdown_inline, nginx, php, prisma,
> python, query, regex, requirements, rust, scss, sql, ssh_config, svelte, astro, terraform, toml, tsx,
> typescript, vim, vimdoc, vue, xml, yaml

**Other languages install themselves:** when you open a file whose parser is missing but available, it's
installed in the background and highlighting turns on when it's ready. `:TSUpdate` updates every parser.

## Adding a language

See [customization.md](customization.md#add-a-language-server).
