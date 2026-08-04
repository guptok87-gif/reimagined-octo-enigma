#!/usr/bin/env bash
set -euo pipefail

# Non-interactive PR creation script for adding features/copilot/plans.md to mintlify/starter via a fork.
# Requirements: git, gh (GitHub CLI) authenticated.
# Optional environment variables:
#   REVIEWERS - comma-separated list of reviewers to pass to --reviewer
#   LABELS    - comma-separated list of labels to pass to --label (default: "documentation")
#   ASSIGNEE  - GitHub username to pass to --assignee (optional)
#   DRAFT     - set to "1" to create a draft PR; default is "0" (normal PR)
#   USE_SSH   - set to "1" to use SSH clone (git@github.com:...), default is HTTPS
#
# Usage example:
#   REVIEWERS="alice,bob" LABELS="documentation,needs-review" ASSIGNEE="alice" ./create_copilot_plans_pr.sh
#   To force draft: DRAFT=1 ./create_copilot_plans_pr.sh
#   To use SSH: USE_SSH=1 ./create_copilot_plans_pr.sh

export GH_TERMINAL_PROMPT=0

UPSTREAM="mintlify/starter"
BRANCH="add/copilot-plans"
FILE_PATH="features/copilot/plans.md"
COMMIT_MSG="Add features/copilot/plans.md — Copilot Plans landing and plan overview"
PR_TITLE="Add Copilot Plans landing page"

# Default DRAFT to 0 (normal PR) unless explicitly set
DRAFT="${DRAFT:-0}"
# Default label if none provided
LABELS="${LABELS:-documentation}"

# Check tools
if ! command -v gh >/dev/null 2>&1; then
  echo "ERROR: gh (GitHub CLI) is required. Install and authenticate: https://cli.github.com/"
  exit 1
fi
if ! command -v git >/dev/null 2>&1; then
  echo "ERROR: git is required."
  exit 1
fi

# Get authenticated user
USER=$(gh api user --jq '.login') || { echo "Failed to get gh user (are you logged in?)"; exit 1; }
echo "Authenticated as: $USER"

# Fork upstream if missing
if gh repo view "$USER/starter" >/dev/null 2>&1; then
  echo "Fork already exists: $USER/starter"
else
  echo "Forking $UPSTREAM to your account..."
  gh repo fork "$UPSTREAM" --clone=false
fi

# Determine upstream default branch
BASE_BRANCH=$(gh repo view "$UPSTREAM" --json defaultBranchRef --jq '.defaultBranchRef.name' 2>/dev/null || echo "main")
echo "Using base branch: $BASE_BRANCH"

# Decide clone URL (HTTPS by default, SSH if USE_SSH=1)
if [ "${USE_SSH:-0}" = "1" ]; then
  CLONE_URL="git@github.com:${USER}/starter.git"
else
  CLONE_URL="https://github.com/${USER}/starter.git"
fi

# Clone fork if needed
if [ -d "starter" ]; then
  echo "Directory 'starter' already exists; using existing copy."
else
  echo "Cloning fork $CLONE_URL ..."
  git clone "$CLONE_URL"
fi

cd starter

# Ensure clean working tree
if [ -n "$(git status --porcelain)" ]; then
  echo "ERROR: Working directory not clean. Commit or stash changes in starter/ first."
  exit 1
fi

# Create and switch to branch
git fetch origin
git checkout -b "$BRANCH"

# Create directories and file
mkdir -p "$(dirname "$FILE_PATH")"

cat > "$FILE_PATH" <<'EOF'
# Pełna automatyzacja pracy zdalnej

Pełna automatyzacja pracy zdalnej — usprawnij, zarządzanie zadaniami i przepływy pracy dzięki Copilot Plans. Zamiast ręcznego koordynowania systemu, skonfiguruj inteligentne sterowanie i szablony, które wykonają gotowe prace za Ciebie.

## Najważniejsze cechy
- Automatyczne przypisywanie zadań i priorytetów na podstawie reguł i kontekstu.
- Generowanie planów sprintu i harmonogramów z uwzględnieniem dostępności zespołu.
- Integracje z popularnymi narzędziami (Slack, Teams, GitHub, Jira, Calendar).
- Szablony procesów: onboarding, release, codzienne synci, retrospektywy.
- Powiadomienia i eskalacje: reguły alertów, przypomnienia i automatyczne eskalacje.
- Raporty i metryki: postęp prac, obciążenie zespołu, przewidywany termin zakończenia.
- Obsługa wielu stref czasowych i pracy asynchronicznej.

## Jak to działa (skrót)
1. Wybierz lub utwórz szablon procesu (np. „Onboarding”, „Sprint Planning”).
2. Skonfiguruj reguły automatyzacji (kto, kiedy, jakie akcje).
3. Połącz integracje (repozytoria, komunikatory, kalendarze).
4. Copilot Plans uruchamia zadania, wysyła powiadomienia i aktualizuje statusy automatycznie.
5. Monitoruj postęp w dashboardzie i dostosowuj reguły w locie.

## Proponowane plany
- Free
  - Podstawowe szablony (do 3)
  - Integracje: GitHub, Calendar (podstawowe)
  - Automatyzacje: limit 50 akcji/msc
  - Podstawowe raporty
- Pro
  - Wszystkie szablony i niestandardowe szablony
  - Integracje premium: Slack, Teams, Jira
  - Nieograniczone automatyzacje
  - Zaawansowane raporty i eksport danych
  - Priorytetowe wsparcie
- Enterprise
  - Wszystko z Pro + zarządzanie wieloma organizacjami
  - SSO / SAML, polityki bezpieczeństwa
  - SLA i dedykowany onboarding
  - Możliwość wdrożenia dedykowanego (on-prem / VPC)
  - Integracje custom (API + webhooki)

(Uwaga: ceny i limity dostosuj do polityki firmy — powyżej podane są propozycje funkcjonalne.)

## Scenariusze użycia
- Zespoły rozproszone: automatyczne planowanie spotkań i synchronizacja z kalendarzami.
- Onboarding nowych członków: automatyczne tworzenie zadań i nadawanie uprawnień.
- Release management: uruchamianie checklist, przypisywanie testów i eskalacja problemów.
- Operacje i support: automatyczne eskalacje SLA i generowanie raportów.

## Integracje
- GitHub: tworzenie issue, przypisywanie PR, zamykanie zadań po mergu.
- Jira: synchronizacja ticketów i statusów.
- Slack / Teams: powiadomienia, akcje z poziomu czatu.
- Kalendarze: planowanie wydarzeń i dostępność zespołu.
- Webhooky / API: możliwość podłączenia niestandardowych systemów.

## Bezpieczeństwo i prywatność
- Role i uprawnienia: granularne kontrole dostępu do automatyzacji i danych.
- Audyt: pełna historia akcji i zmian reguł.
- SSO/SCIM dla Enterprise (opcjonalnie).
- Zgodność z politykami prywatności i możliwością eksportu danych.

## Najczęściej zadawane pytania (FAQ)
Q: Jak rozpocząć korzystanie z Copilot Plans?  
A: Wybierz szablon, skonfiguruj reguły i podłącz integracje — to zazwyczaj zajmuje kilka minut.

Q: Czy mogę tworzyć własne reguły automatyzacji?  
A: Tak — oferujemy edytor reguł z warunkami (IF/THEN) i akcjami, a także możliwość testowania reguł przed uruchomieniem.

Q: Czy dane są przechowywane bezpiecznie?  
A: Tak — oferujemy szyfrowanie w tranzycie i w spoczynku oraz opcje zgodne z wymaganiami Enterprise.

Q: Czy mogę zintegrować Copilot Plans z moim systemem CI/CD?  
A: Tak — dostępne są webhooki i API do wyzwalania akcji w zewnętrznych pipeline'ach.

## Wezwanie do działania
Chcesz przetestować Copilot Plans w swoim zespole?  
- Dla szybkiego startu: wybierz plan Free i wypróbuj przykładowy szablon „Sprint Planning”.  
- Dla wdrożeń firmowych: skontaktuj się z nami przez issues/PR lub napisz na support@example.com, aby umówić demo i onboarding Enterprise.

---
Plik generowany automatycznie — dostosuj opisy planów i ceny przed publikacją.
EOF

# Stage, commit, push
git add "$FILE_PATH"
git commit -m "$COMMIT_MSG"
git push --set-upstream origin "$BRANCH"

# Prepare PR body
PR_BODY_FILE="$(mktemp)"
cat > "$PR_BODY_FILE" <<EOF
Dodaje plik \`$FILE_PATH\` opisujący funkcje Copilot Plans, proponowane plany (Free/Pro/Enterprise), scenariusze użycia i FAQ.

Proszę o review treści i uzupełnienie cennika przed mergem.
EOF

# Build gh pr create arguments non-interactively, without empty flags
PR_ARGS=(--base "$BASE_BRANCH" --head "${USER}:${BRANCH}" --title "$PR_TITLE" --body-file "$PR_BODY_FILE")

# Optionally add reviewers/labels/assignee if environment variables are set (non-empty)
if [ -n "${REVIEWERS:-}" ]; then
  PR_ARGS+=(--reviewer "$REVIEWERS")
fi
if [ -n "${LABELS:-}" ]; then
  PR_ARGS+=(--label "$LABELS")
fi
if [ -n "${ASSIGNEE:-}" ]; then
  PR_ARGS+=(--assignee "$ASSIGNEE")
fi

# Add --draft only if DRAFT != "0"
if [ "$DRAFT" != "0" ]; then
  PR_ARGS+=(--draft)
  echo "Creating PR as draft"
else
  echo "Creating PR as normal (non-draft)"
fi

# Create PR (non-interactive)
gh pr create "${PR_ARGS[@]}"

echo "PR created (or opened). Cleanup."
rm -f "$PR_BODY_FILE"

echo "Done. If you want to edit the file before PR approval, run 'git checkout $BRANCH' and make changes, then commit & push."
