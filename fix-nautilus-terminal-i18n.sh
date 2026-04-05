#!/bin/bash
#
# fix-nautilus-terminal-i18n.sh
# 修复 Nautilus 文件管理器右键菜单 "Open in Terminal" 中文翻译
#
# 使用方法:
#   chmod +x fix-nautilus-terminal-i18n.sh
#   sudo ./fix-nautilus-terminal-i18n.sh
#
# 作者: ronalp
# 日期: 2025-04-05
#

set -e

# 颜色定义
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m' # No Color

# 检查是否以 root 运行
if [ "$EUID" -ne 0 ]; then
    echo -e "${RED}请使用 sudo 运行此脚本${NC}"
    exit 1
fi

# 检查 gettext 工具
if ! command -v msgunfmt &> /dev/null || ! command -v msgfmt &> /dev/null; then
    echo -e "${YELLOW}正在安装 gettext 工具...${NC}"
    apt-get update && apt-get install -y gettext
fi

# 定义变量
LOCALE_DIR="/usr/share/locale-langpack/zh_CN/LC_MESSAGES"
NAUTILUS_MO="$LOCALE_DIR/nautilus.mo"
TEMP_DIR=$(mktemp -d)
NAUTILUS_PO="$TEMP_DIR/nautilus.po"

echo -e "${GREEN}=== Nautilus 终端菜单中文汉化脚本 ===${NC}"
echo ""

# 检查翻译文件是否存在
if [ ! -f "$NAUTILUS_MO" ]; then
    echo -e "${RED}错误: 未找到 nautilus 翻译文件: $NAUTILUS_MO${NC}"
    echo "请确保已安装中文语言包:"
    echo "  sudo apt-get install language-pack-zh-hans"
    exit 1
fi

# 备份原始翻译文件
BACKUP_FILE="$LOCALE_DIR/nautilus.mo.bak.$(date +%Y%m%d%H%M%S)"
echo -e "${YELLOW}正在备份原始翻译文件...${NC}"
cp "$NAUTILUS_MO" "$BACKUP_FILE"
echo "备份保存至: $BACKUP_FILE"

# 解压翻译文件
echo -e "${YELLOW}正在解压翻译文件...${NC}"
msgunfmt "$NAUTILUS_MO" -o "$NAUTILUS_PO"

# 检查是否已有翻译
if grep -q "msgid \"Open in T_erminal\"" "$NAUTILUS_PO"; then
    # 检查翻译是否正确
    CURRENT_TRANS=$(grep -A1 "msgid \"Open in T_erminal\"" "$NAUTILUS_PO" | grep "msgstr" | sed 's/msgstr "//;s/"$//')
    if [ "$CURRENT_TRANS" = "在终端中打开(_E)" ]; then
        echo -e "${GREEN}翻译已存在且正确，无需修改${NC}"
    else
        # 更新翻译
        echo -e "${YELLOW}正在更新翻译...${NC}"
        sed -i '/msgid "Open in T_erminal"/{n;s/msgstr ".*"/msgstr "在终端中打开(_E)"/}' "$NAUTILUS_PO"
    fi
else
    # 添加新翻译
    echo -e "${YELLOW}正在添加翻译条目...${NC}"
    # 在 "Open in New _Window" 后面添加
    sed -i '/msgid "Open in New _Window"/{n;N;a\
\
msgid "Open in T_erminal"\
msgstr "在终端中打开(_E)"
}' "$NAUTILUS_PO"
fi

# 同样处理 "Open in Consol_e"
if grep -q "msgid \"Open in Consol_e\"" "$NAUTILUS_PO"; then
    sed -i '/msgid "Open in Consol_e"/{n;s/msgstr ".*"/msgstr "在控制台打开(_E)"/}' "$NAUTILUS_PO"
fi

# 重新编译翻译文件
echo -e "${YELLOW}正在编译翻译文件...${NC}"
msgfmt -o "$TEMP_DIR/nautilus.mo" "$NAUTILUS_PO"

# 替换系统翻译文件
echo -e "${YELLOW}正在替换系统翻译文件...${NC}"
cp "$TEMP_DIR/nautilus.mo" "$NAUTILUS_MO"

# 清理临时文件
rm -rf "$TEMP_DIR"

# 重启 nautilus
echo -e "${YELLOW}正在重启 nautilus...${NC}"
if pgrep -x nautilus > /dev/null; then
    sudo -u $SUDO_USER nautilus -q 2>/dev/null || true
fi

echo ""
echo -e "${GREEN}=== 汉化完成 ===${NC}"
echo "现在打开文件管理器，右键点击目录即可看到 \"在终端中打开(E)\" 菜单项"
echo ""
echo "如需恢复原始翻译，执行:"
echo "  sudo cp $BACKUP_FILE $NAUTILUS_MO"
