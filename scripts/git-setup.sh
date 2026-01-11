#!/bin/bash
# Git Bash专用环境初始化脚本（修复版）

echo "🚀 Git Bash环境初始化"
echo "========================"

# 检查是否在Git Bash中
if [[ "$MSYSTEM" != "MINGW"* ]] && [[ "$OSTYPE" != "msys" ]] && [[ "$OSTYPE" != "cygwin" ]]; then
    echo "⚠️  警告：建议在Git Bash中运行此脚本"
    read -p "继续？(y/n): " -n 1 -r
    echo
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        exit 1
    fi
fi

# 1. 检查Git
if ! command -v git &> /dev/null; then
    echo "❌ Git未安装，请先安装Git for Windows"
    echo "📥 下载: https://git-scm.com/download/win"
    exit 1
fi

# 显示Git版本
echo "✅ Git版本: $(git --version)"

# 2. 检查Python
if ! command -v python &> /dev/null; then
    if command -v python3 &> /dev/null; then
        echo "ℹ️  使用python3作为python"
        alias python=python3
    else
        echo "❌ Python未安装，请安装Python 3.10+"
        exit 1
    fi
fi

echo "✅ Python版本: $(python --version 2>&1)"

# 3. 配置Git优化设置
echo "⚙️  配置Git Bash优化设置..."

# 基础配置
git config core.autocrlf true           # Windows换行符处理
git config core.quotepath false         # 防中文乱码
git config core.fscache true            # 启用文件缓存
git config credential.helper store      # 保存凭证

# 颜色输出
git config color.ui auto
git config color.branch auto
git config color.diff auto
git config color.status auto

# 别名设置（可选）
git config alias.co checkout
git config alias.br branch
git config alias.ci commit
git config alias.st status
git config alias.lg "log --oneline --graph --all --decorate -20"

# 4. 设置Git钩子（简化版）
echo "🎣 配置Git钩子..."
mkdir -p .githooks

cat > .githooks/pre-commit << 'GITHOOK'
#!/bin/bash
echo "🔍 Git Bash预提交检查..."

# 检查.py文件语法
if git diff --cached --name-only | grep -q '\.py$'; then
    echo "🐍 检查Python语法..."
    for file in $(git diff --cached --name-only --diff-filter=ACM | grep '\.py$'); do
        if ! python -m py_compile "$file" 2>/dev/null; then
            echo "❌ 语法错误: $file"
            exit 1
        fi
    done
fi

# 检查文件大小（警告但不阻止）
MAX_SIZE=10485760  # 10MB
for file in $(git diff --cached --name-only --diff-filter=ACM); do
    size=$(wc -c < "$file" 2>/dev/null || echo 0)
    if [ "$size" -gt "$MAX_SIZE" ]; then
        echo "⚠️  大文件警告: $file ($((size/1024/1024))MB)"
    fi
done

echo "✅ 预提交检查完成"
GITHOOK

chmod +x .githooks/pre-commit
git config core.hooksPath .githooks

# 5. 设置快捷命令 - 修复版
echo "🚀 设置ireso项目快捷命令..."

# 创建专门的别名文件
cat > ~/.ireso_aliases << 'ALIASES'
# ireso项目快捷命令
alias ireso-start='./scripts/git-workflow.sh start'
alias ireso-finish='./scripts/git-workflow.sh finish'
alias ireso-update='./scripts/git-workflow.sh update'
alias ireso-status='./scripts/git-workflow.sh status'
alias ireso-deploy='./scripts/deploy.sh'
ALIASES

# 添加到 ~/.bashrc（如果不存在的话）
if ! grep -q "\.ireso_aliases" ~/.bashrc; then
    echo "" >> ~/.bashrc
    echo "# 加载ireso项目别名" >> ~/.bashrc
    echo "if [ -f ~/.ireso_aliases ]; then" >> ~/.bashrc
    echo "    . ~/.ireso_aliases" >> ~/.bashrc
    echo "    echo \"✅ ireso项目快捷命令已加载\"" >> ~/.bashrc
    echo "fi" >> ~/.bashrc
fi

# 立即加载别名到当前会话
if [ -f ~/.ireso_aliases ]; then
    . ~/.ireso_aliases
fi

# 6. 设置脚本权限
chmod +x scripts/*.sh 2>/dev/null || true

echo ""
echo "========================"
echo "🎉 Git Bash环境初始化完成！"
echo ""
echo "📋 别名已设置，可以立即使用："
echo "  ireso-start <任务名>    # 开始新功能"
echo "  ireso-finish           # 完成任务"
echo "  ireso-update           # 更新代码"
echo "  ireso-status           # 查看状态"
echo "  ireso-deploy           # 部署测试"
echo ""
echo "💡 如果仍然提示命令找不到，请运行："
echo "  source ~/.bashrc"
