#!/usr/bin/env bash
# grill-me-jev Installer for Google Antigravity
# Supports: Global install (~/.gemini/config), Workspace install (.agents), and Plugin install

set -e

# Colors
GREEN='\033[0;32m'
BLUE='\033[0;34m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

echo -e "${BLUE}======================================================${NC}"
echo -e "${BLUE}  🔥 Grill-Me Jev Installer (for Antigravity)        ${NC}"
echo -e "${BLUE}======================================================${NC}"

SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
INSTALL_MODE="global"

for arg in "$@"; do
  case $arg in
    --workspace|-w)
      INSTALL_MODE="workspace"
      shift
      ;;
    --plugin|-p)
      INSTALL_MODE="plugin"
      shift
      ;;
    --help|-h)
      echo "Usage: ./install.sh [OPTIONS]"
      echo ""
      echo "Options:"
      echo "  (default)          Install globally to ~/.gemini/config/ (available across all projects)"
      echo "  -w, --workspace    Install locally into current workspace's .agents/ directory"
      echo "  -p, --plugin       Install as a bundled plugin into ~/.gemini/config/plugins/grill-me-jev/"
      echo "  -h, --help         Show this help message"
      exit 0
      ;;
  esac
done

if [ "$INSTALL_MODE" = "workspace" ]; then
  TARGET_SKILL_DIR=".agents/skills/grill-me-jev"
  TARGET_RULE_DIR=".agents/rules"
  echo -e "${YELLOW}Mode: Workspace Local Installation (.agents/)${NC}"

  mkdir -p "$TARGET_SKILL_DIR" "$TARGET_RULE_DIR"
  cp "$SCRIPT_DIR/skills/grill-me-jev/SKILL.md" "$TARGET_SKILL_DIR/SKILL.md"
  cp "$SCRIPT_DIR/rules/grill_me_jev.md" "$TARGET_RULE_DIR/grill_me_jev.md"

  echo -e "${GREEN}✓ Installed to workspace: $TARGET_SKILL_DIR/SKILL.md${NC}"
  echo -e "${GREEN}✓ Installed to workspace: $TARGET_RULE_DIR/grill_me_jev.md${NC}"

elif [ "$INSTALL_MODE" = "plugin" ]; then
  TARGET_PLUGIN_DIR="$HOME/.gemini/config/plugins/grill-me-jev"
  echo -e "${YELLOW}Mode: Global Plugin Bundle (~/.gemini/config/plugins/grill-me-jev)${NC}"

  mkdir -p "$TARGET_PLUGIN_DIR/skills/grill-me-jev" "$TARGET_PLUGIN_DIR/rules"
  cp "$SCRIPT_DIR/plugin.json" "$TARGET_PLUGIN_DIR/plugin.json"
  cp "$SCRIPT_DIR/skills/grill-me-jev/SKILL.md" "$TARGET_PLUGIN_DIR/skills/grill-me-jev/SKILL.md"
  cp "$SCRIPT_DIR/rules/grill_me_jev.md" "$TARGET_PLUGIN_DIR/rules/grill_me_jev.md"

  echo -e "${GREEN}✓ Installed plugin to: $TARGET_PLUGIN_DIR${NC}"

else
  TARGET_SKILL_DIR="$HOME/.gemini/config/skills/grill-me-jev"
  TARGET_RULE_DIR="$HOME/.gemini/config/rules"
  echo -e "${YELLOW}Mode: Global Installation (~/.gemini/config/)${NC}"

  mkdir -p "$TARGET_SKILL_DIR" "$TARGET_RULE_DIR"
  cp "$SCRIPT_DIR/skills/grill-me-jev/SKILL.md" "$TARGET_SKILL_DIR/SKILL.md"
  cp "$SCRIPT_DIR/rules/grill_me_jev.md" "$TARGET_RULE_DIR/grill_me_jev.md"

  echo -e "${GREEN}✓ Installed globally: $TARGET_SKILL_DIR/SKILL.md${NC}"
  echo -e "${GREEN}✓ Installed globally: $TARGET_RULE_DIR/grill_me_jev.md${NC}"
fi

echo ""
echo -e "${GREEN}🎉 grill-me-jev installation complete!${NC}"
echo -e "You can now trigger it inside Antigravity using:"
echo -e "  👉 ${BLUE}/grill-me-jev${NC}"
echo -e "  👉 ${BLUE}/grill-me:jev${NC}"
echo -e "  👉 Or ask: 'grill-me-jev로 설계 인터뷰 진행해줘'${NC}"
echo ""
