# Ubuntu i18n Fix

Ubuntu 系统中文翻译修复脚本集合。

## 脚本列表

### fix-nautilus-terminal-i18n.sh

修复 Nautilus 文件管理器右键菜单 "Open in Terminal" 中文翻译。

**问题**: Ubuntu 26.04 (及部分其他版本) 中，Nautilus 文件管理器右键菜单的 "Open in Terminal" 选项显示为英文，即使系统语言设置为中文。

**解决**: 将 "Open in Terminal" 翻译为 "在终端中打开(E)"。

## 使用方法

### 方法一：直接运行

```bash
# 克隆仓库
git clone https://github.com/motogodfather/ubuntu-i18n-fix.git
cd ubuntu-i18n-fix

# 添加执行权限
chmod +x fix-nautilus-terminal-i18n.sh

# 运行脚本 (需要 sudo 权限)
sudo ./fix-nautilus-terminal-i18n.sh
```

### 方法二：一键执行

```bash
curl -sSL https://raw.githubusercontent.com/motogodfather/ubuntu-i18n-fix/main/fix-nautilus-terminal-i18n.sh | sudo bash
```

## 系统要求

- Ubuntu 22.04+ / Debian 12+
- 已安装中文语言包 (`language-pack-zh-hans`)

## 恢复原始翻译

脚本会自动备份原始翻译文件，恢复方法：

```bash
# 查看备份文件
ls /usr/share/locale-langpack/zh_CN/LC_MESSAGES/nautilus.mo.bak.*

# 恢复
sudo cp /usr/share/locale-langpack/zh_CN/LC_MESSAGES/nautilus.mo.bak.YYYYMMDDHHMMSS \
     /usr/share/locale-langpack/zh_CN/LC_MESSAGES/nautilus.mo

# 重启 nautilus
nautilus -q
```

## 原理说明

1. 解压 Nautilus 的翻译文件 (`nautilus.mo`) 为文本格式 (`.po`)
2. 添加/修改翻译条目:
   - `Open in T_erminal` → `在终端中打开(_E)`
   - `Open in Consol_e` → `在控制台打开(_E)`
3. 重新编译为二进制格式 (`.mo`)
4. 替换系统翻译文件
5. 重启 Nautilus 使翻译生效

## 相关文件

| 文件 | 路径 |
|------|------|
| Nautilus 翻译文件 | `/usr/share/locale-langpack/zh_CN/LC_MESSAGES/nautilus.mo` |
| Ding 扩展翻译文件 | `/usr/share/locale-langpack/zh_CN/LC_MESSAGES/ding.mo` |

## License

MIT License
