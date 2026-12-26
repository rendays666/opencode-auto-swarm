# OpenCode Auto-Swarm

Konfigurasi OpenCode V2 agar setiap tugas non-trivial otomatis dijalankan oleh **swarm paralel** (orkestrator + worker + reviewer), dengan eksekusi build/test diserahkan ke GitHub Actions/CI (bukan di HP).

## Install di HP kedua (lewat AI/OpenCode)

Minta AI di HP kedua:

> Baca https://github.com/rendays666/opencode-auto-swarm lalu install auto-swarm di lingkungan ini sesuai README.

Atau lewat shell:

```sh
git clone https://github.com/rendays666/opencode-auto-swarm.git /tmp/opencode-auto-swarm
sh /tmp/opencode-auto-swarm/install.sh
```

Installer menyalin konfigurasi ke `~/.config/opencode` (atau `$XDG_CONFIG_HOME/opencode`) dan menggabungkan setelan penting ke `opencode.jsonc` yang sudah ada (dengan backup `.bak`). Perubahan config OpenCode V2 berlaku live tanpa restart; sesi baru otomatis memakai agent `swarm-orchestrator`.

## Isi

| Path | Fungsi |
|---|---|
| `config/AGENTS.md` | Aturan global auto-swarm untuk semua sesi/agent + larangan build lokal |
| `config/agents/swarm-orchestrator.md` | Primary/default agent: dekomposisi → spawn worker paralel → sintesis |
| `config/agents/swarm-fast.md` | Worker cepat read-only: riset/eksplorasi (`deepseek-v4.1-flash`) |
| `config/agents/swarm-strong.md` | Worker reasoning/desain read-only (`qwen4-max`) |
| `config/agents/swarm-code.md` | Worker draft kode/patch/PR/test sebagai teks (`qwen4-max`) |
| `config/agents/swarm-reviewer.md` | Verifier independen (`qwen4-max`) |
| `config/commands/swarm.md` | Command manual `/swarm <tugas>` untuk swarm maksimal |
| `config/skills/auto-swarm/SKILL.md` | Playbook swarm |
| `config/skills/auto-swarm/references/github-ci.yml` | Template GitHub Actions (Node/Python) — build/test di CI |
| `config/opencode.jsonc` | Template config default |

## Peta model

| Peran | Agent | Model |
|---|---|---|
| Orchestrator | `swarm-orchestrator` | `alibaba-token-plan/deepseek-v4.1-flash-1214` |
| Riset cepat | `swarm-fast` | `alibaba-token-plan/deepseek-v4.1-flash` |
| Reasoning/desain | `swarm-strong` | `alibaba-token-plan/qwen4-max` |
| Draft kode | `swarm-code` | `alibaba-token-plan/qwen4-max` |
| Review | `swarm-reviewer` | `alibaba-token-plan/qwen4-max` |

Jangan pakai `alibaba-token-plan/kimi-*` (403/denied) atau `alibaba-token-plan/qwen3.8-flash` (salah hitung di benchmark). Fallback gratis: `opencode/deepseek-v4.1-flash-free`, `opencode/nemotron-3.5-lightning-free`, `opencode/flint-v1.1-free`.

## Aturan build

Di HP hanya boleh analisis/drafting. Untuk build/install/test/deploy, swarm menghasilkan spec/diff/PR + workflow CI, lalu GitHub Actions yang mengeksekusi.

## Uninstall

Hapus file yang ditambahkan:

```sh
rm -f ~/.config/opencode/AGENTS.md
rm -f ~/.config/opencode/agents/swarm-*.md
rm -f ~/.config/opencode/commands/swarm.md
rm -rf ~/.config/opencode/skills/auto-swarm
```

Lalu kembalikan `~/.config/opencode/opencode.jsonc.bak` bila ada, dan hapus `default_agent`/`model` yang terkait auto-swarm.
