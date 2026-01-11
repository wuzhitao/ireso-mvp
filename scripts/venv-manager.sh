#!/bin/bash
# 虚拟环境管理脚本（适配新项目结构）

# 脚本所在的目录
SCRIPT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
# 项目根目录（相对于脚本位置）
PROJECT_ROOT="project"
# 完整项目路径
PROJECT_PATH="$SCRIPT_DIR/../$PROJECT_ROOT"
VENV_DIR="$PROJECT_PATH/venv"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
NC='\033[0m'

# 显示帮助信息
show_help() {
    echo -e "${BLUE}虚拟环境管理脚本 v2.0${NC}"
    echo "=============================="
    echo "使用方法: $0 <命令> [选项]"
    echo ""
    echo -e "${CYAN}主要命令:${NC}"
    echo "  create        - 在 $PROJECT_ROOT/venv 创建虚拟环境"
    echo "  activate      - 激活虚拟环境"
    echo "  deactivate    - 退出虚拟环境"
    echo "  install       - 安装项目依赖"
    echo "  status        - 查看虚拟环境状态"
    echo "  remove        - 删除虚拟环境"
    echo "  check         - 检查Python环境"
    echo ""
    echo -e "${CYAN}VSCode集成命令:${NC}"
    echo "  vscode-setup  - 设置VSCode配置"
    echo "  vscode-activate - VSCode任务专用激活"
    echo ""
    echo -e "${CYAN}管理命令:${NC}"
    echo "  update        - 更新所有依赖"
    echo "  freeze        - 冻结依赖到requirements.txt"
    echo "  clean         - 清理Python缓存文件"
    echo ""
    echo -e "${CYAN}选项:${NC}"
    echo "  --force       - 强制操作（如强制删除）"
    echo "  --quiet       - 安静模式，减少输出"
    echo ""
    echo -e "${CYAN}示例:${NC}"
    echo "  $0 create                   # 创建虚拟环境"
    echo "  $0 activate                 # 激活虚拟环境"
    echo "  $0 install                  # 安装依赖"
    echo "  $0 status                   # 查看状态"
    echo "  $0 vscode-setup             # 设置VSCode"
    echo "  $0 update                   # 更新依赖"
    echo ""
    echo -e "${CYAN}路径信息:${NC}"
    echo "  脚本位置: $SCRIPT_DIR"
    echo "  项目目录: $PROJECT_PATH"
    echo "  虚拟环境: $VENV_DIR"
}

# 检查Python环境
check_python() {
    echo -e "${CYAN}🐍 检查Python环境...${NC}"
    
    local python_cmd=""
    
    # 确定Python命令
    if command -v python &> /dev/null; then
        python_cmd="python"
    elif command -v python3 &> /dev/null; then
        python_cmd="python3"
    else
        echo -e "${RED}❌ Python未安装${NC}"
        echo "请从以下地址下载安装:"
        echo "  https://www.python.org/downloads/"
        echo "安装时请勾选 'Add Python to PATH'"
        return 1
    fi
    
    local version=$($python_cmd --version 2>&1)
    echo -e "${GREEN}✅ $version${NC}"
    
    # 检查Python版本
    echo -e "${CYAN}检查Python版本...${NC}"
    $python_cmd -c "
import sys
version = sys.version_info
print(f'    版本: {version.major}.{version.minor}.{version.micro}')
if version.major == 3 and version.minor >= 10:
    print('${GREEN}    ✅ Python版本 >= 3.10${NC}')
else:
    print('${YELLOW}    ⚠️  Python版本较低 (< 3.10)${NC}')
    print('${YELLOW}    推荐升级到Python 3.10+${NC}')
"
    
    # 显示Python路径
    local python_path=$(which $python_cmd)
    echo -e "${CYAN}Python路径:${NC} $python_path"
    
    return 0
}

# 检查项目目录
check_project_dir() {
    if [ ! -d "$PROJECT_PATH" ]; then
        echo -e "${RED}❌ 项目目录 '$PROJECT_PATH' 不存在${NC}"
        echo "当前脚本目录: $SCRIPT_DIR"
        echo "期望项目路径: $PROJECT_PATH"
        echo ""
        echo -e "${YELLOW}请检查目录结构:${NC}"
        echo "  项目根目录应该包含:"
        echo "    - scripts/venv-manager.sh"
        echo "    - project/ (代码目录)"
        return 1
    fi
    return 0
}

# 进入项目目录
enter_project_dir() {
    if [ ! -d "$PROJECT_PATH" ]; then
        return 1
    fi
    
    cd "$PROJECT_PATH" || {
        echo -e "${RED}❌ 无法进入项目目录: $PROJECT_PATH${NC}"
        return 1
    }
    return 0
}

# 创建虚拟环境
create_venv() {
    echo -e "${BLUE}🚀 创建虚拟环境${NC}"
    echo "=============================="
    
    # 检查项目目录
    if ! check_project_dir; then
        return 1
    fi
    
    # 进入项目目录
    if ! enter_project_dir; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    echo -e "${CYAN}目标虚拟环境:${NC} $(pwd)/venv"
    
    # 检查是否已存在虚拟环境
    if [ -d "venv" ]; then
        echo -e "${YELLOW}⚠️  虚拟环境已存在${NC}"
        
        # 检查是否有强制选项
        local force_option=false
        for arg in "$@"; do
            if [ "$arg" = "--force" ]; then
                force_option=true
                break
            fi
        done
        
        if [ "$force_option" = true ]; then
            echo -e "${YELLOW}强制删除现有虚拟环境...${NC}"
            rm -rf "venv"
        else
            read -p "是否重新创建？(y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                echo "删除现有虚拟环境..."
                rm -rf "venv"
            else
                echo -e "${YELLOW}⚠️  取消创建，使用现有虚拟环境${NC}"
                return 0
            fi
        fi
    fi
    
    # 确定Python命令
    local python_cmd=""
    if command -v python &> /dev/null; then
        python_cmd="python"
    elif command -v python3 &> /dev/null; then
        python_cmd="python3"
    else
        echo -e "${RED}❌ 未找到Python命令${NC}"
        return 1
    fi
    
    echo -e "${CYAN}使用Python:${NC} $(which $python_cmd)"
    echo -e "${CYAN}创建虚拟环境...${NC}"
    
    # 创建虚拟环境
    if ! $python_cmd -m venv "venv"; then
        echo -e "${RED}❌ 虚拟环境创建失败${NC}"
        echo -e "${YELLOW}可能的原因:${NC}"
        echo "  1. Python venv模块未安装"
        echo "  2. 权限不足"
        echo "  3. 磁盘空间不足"
        echo ""
        echo -e "${YELLOW}解决方案:${NC}"
        echo "  1. 确保Python正确安装: $python_cmd --version"
        echo "  2. 尝试使用管理员权限运行"
        return 1
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 虚拟环境创建成功${NC}"
        echo -e "${CYAN}路径:${NC} $(pwd)/venv"
        
        # 检查激活脚本
        if [ -f "venv/Scripts/activate" ]; then
            echo -e "${CYAN}激活脚本:${NC} venv/Scripts/activate (Windows)"
            echo -e "${CYAN}激活命令:${NC} source $(pwd)/venv/Scripts/activate"
        elif [ -f "venv/bin/activate" ]; then
            echo -e "${CYAN}激活脚本:${NC} venv/bin/activate (Linux/Mac)"
            echo -e "${CYAN}激活命令:${NC} source $(pwd)/venv/bin/activate"
        fi
        
        # 检查Python可执行文件
        if [ -f "venv/Scripts/python.exe" ]; then
            echo -e "${CYAN}Python可执行文件:${NC} venv/Scripts/python.exe"
        elif [ -f "venv/bin/python" ]; then
            echo -e "${CYAN}Python可执行文件:${NC} venv/bin/python"
        fi
        
        echo ""
        echo -e "${GREEN}🎉 虚拟环境创建完成！${NC}"
        echo -e "${CYAN}下一步:${NC}"
        echo "  1. 激活虚拟环境: $0 activate"
        echo "  2. 安装依赖: $0 install"
        echo "  3. 检查状态: $0 status"
    else
        echo -e "${RED}❌ 虚拟环境创建失败${NC}"
        return 1
    fi
}

# 激活虚拟环境
activate_venv() {
    echo -e "${BLUE}🚀 激活虚拟环境${NC}"
    echo "=============================="
    
    # 检查项目目录
    if ! check_project_dir; then
        return 1
    fi
    
    # 检查虚拟环境是否存在
    if [ ! -d "$VENV_DIR" ]; then
        echo -e "${RED}❌ 虚拟环境不存在: $VENV_DIR${NC}"
        echo -e "${YELLOW}请先运行以下命令创建虚拟环境:${NC}"
        echo "  $0 create"
        return 1
    fi
    
    echo -e "${CYAN}虚拟环境位置:${NC} $VENV_DIR"
    
    # 检查是否已在虚拟环境中
    if [[ -n "$VIRTUAL_ENV" ]]; then
        current_venv=$(basename "$VIRTUAL_ENV")
        echo -e "${YELLOW}⚠️  已在虚拟环境中: $current_venv${NC}"
        
        # 如果已经在正确的虚拟环境中，直接返回
        if [[ "$VIRTUAL_ENV" == *"$PROJECT_ROOT/venv"* ]]; then
            echo -e "${GREEN}✅ 已在正确的虚拟环境中${NC}"
            show_venv_info
            return 0
        fi
        
        read -p "是否退出当前环境并激活新环境？(y/N): " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            return 0
        fi
        deactivate 2>/dev/null || true
    fi
    
    # 进入项目目录
    if ! enter_project_dir; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    echo -e "${CYAN}激活虚拟环境...${NC}"
    
    # 尝试不同的激活脚本位置
    if [ -f "venv/Scripts/activate" ]; then
        source "venv/Scripts/activate"
        echo -e "${GREEN}✅ 虚拟环境已激活 (Windows Git Bash)${NC}"
    elif [ -f "venv/bin/activate" ]; then
        source "venv/bin/activate"
        echo -e "${GREEN}✅ 虚拟环境已激活 (Linux/Mac)${NC}"
    else
        echo -e "${RED}❌ 找不到激活脚本${NC}"
        echo "venv目录内容:"
        ls -la "venv/" 2>/dev/null || echo "无法列出venv目录"
        echo ""
        echo -e "${YELLOW}手动激活方法:${NC}"
        echo "  # Windows Git Bash"
        echo "  source $PROJECT_PATH/venv/Scripts/activate"
        echo ""
        echo "  # Linux/Mac"
        echo "  source $PROJECT_PATH/venv/bin/activate"
        echo ""
        echo "  # Windows PowerShell"
        echo "  $PROJECT_PATH\\venv\\Scripts\\Activate.ps1"
        return 1
    fi
    
    show_venv_info
    return 0
}

# 显示虚拟环境信息
show_venv_info() {
    echo ""
    echo -e "${CYAN}📋 虚拟环境信息:${NC}"
    echo -e "${CYAN}  Python路径:${NC} $(which python)"
    echo -e "${CYAN}  Python版本:${NC} $(python --version 2>&1)"
    echo -e "${CYAN}  Pip版本:${NC} $(pip --version 2>&1 | head -1)"
    
    # 设置PYTHONPATH
    export PYTHONPATH="$(pwd)/src:$PYTHONPATH"
    echo -e "${CYAN}  PYTHONPATH:${NC} $(pwd)/src"
    
    # 显示激活的包数量
    local package_count=$(python -m pip list --format=freeze 2>/dev/null | wc -l)
    echo -e "${CYAN}  已安装包:${NC} $package_count 个"
    
    echo ""
    echo -e "${GREEN}🎉 虚拟环境激活成功！${NC}"
}

# 退出虚拟环境
deactivate_venv() {
    echo -e "${BLUE}📤 退出虚拟环境${NC}"
    echo "=============================="
    
    if command -v deactivate &> /dev/null; then
        deactivate
        echo -e "${GREEN}✅ 已退出虚拟环境${NC}"
        
        # 显示当前Python信息
        if command -v python &> /dev/null; then
            echo -e "${CYAN}当前Python:${NC} $(which python)"
            echo -e "${CYAN}当前版本:${NC} $(python --version 2>&1)"
        fi
    else
        echo -e "${YELLOW}⚠️  当前不在虚拟环境中${NC}"
        if [[ -n "$VIRTUAL_ENV" ]]; then
            echo -e "${YELLOW}但 VIRTUAL_ENV 环境变量存在: $VIRTUAL_ENV${NC}"
            echo "可能需要手动清理环境变量"
        fi
    fi
}

# 安装依赖
install_deps() {
    echo -e "${BLUE}📦 安装项目依赖${NC}"
    echo "=============================="
    
    # 检查项目目录
    if ! check_project_dir; then
        return 1
    fi
    
    # 进入项目目录
    if ! enter_project_dir; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    
    # 检查是否在虚拟环境中
    if [[ -z "$VIRTUAL_ENV" ]]; then
        echo -e "${YELLOW}⚠️  不在虚拟环境中${NC}"
        if [ -d "venv" ]; then
            read -p "是否先激活虚拟环境？(y/N): " -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                activate_venv
            else
                echo -e "${YELLOW}⚠️  将在系统Python环境中安装依赖${NC}"
                echo -e "${YELLOW}这可能导致依赖冲突，建议在虚拟环境中安装${NC}"
            fi
        else
            echo -e "${RED}❌ 虚拟环境不存在${NC}"
            echo -e "${YELLOW}请先运行: $0 create${NC}"
            return 1
        fi
    else
        echo -e "${GREEN}✅ 已在虚拟环境中: $(basename "$VIRTUAL_ENV")${NC}"
    fi
    
    # 检查requirements.txt
    if [ ! -f "requirements.txt" ]; then
        echo -e "${RED}❌ 找不到requirements.txt${NC}"
        echo "当前目录 ($(pwd)) 文件:"
        ls -la *.txt 2>/dev/null || echo "  无txt文件"
        
        # 尝试创建示例requirements.txt
        read -p "是否创建示例requirements.txt？(y/N): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            create_sample_requirements
        else
            return 1
        fi
    fi
    
    # 显示依赖信息
    if [ -s "requirements.txt" ]; then
        DEP_COUNT=$(wc -l < requirements.txt)
        echo -e "${CYAN}发现 $DEP_COUNT 个依赖${NC}"
        
        # 显示前几个依赖
        if [ "$DEP_COUNT" -gt 0 ]; then
            echo -e "${CYAN}前5个依赖:${NC}"
            head -5 requirements.txt | while IFS= read -r line; do
                # 跳过空行和注释
                if [[ -n "$line" && ! "$line" =~ ^[[:space:]]*# ]]; then
                    echo "  - $line"
                fi
            done
        fi
    else
        echo -e "${YELLOW}⚠️  requirements.txt为空${NC}"
    fi
    
    # 升级pip
    echo -e "${CYAN}升级pip...${NC}"
    python -m pip install --upgrade pip
    
    # 安装依赖
    echo -e "${CYAN}安装依赖...${NC}"
    
    local quiet_option=false
    for arg in "$@"; do
        if [ "$arg" = "--quiet" ]; then
            quiet_option=true
            break
        fi
    done
    
    if [ "$quiet_option" = true ]; then
        python -m pip install -r requirements.txt -q
    else
        python -m pip install -r requirements.txt
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 依赖安装完成${NC}"
        
        # 显示安装的关键包
        echo -e "${CYAN}已安装的关键包:${NC}"
        python -m pip list | grep -E "(fastapi|uvicorn|pandas|numpy|scikit-learn|sqlalchemy|pydantic|pytest|black|ruff)" | head -15 || echo "未找到关键包"
        
        # 显示安装的包总数
        local total_packages=$(python -m pip list --format=freeze | wc -l)
        echo -e "${CYAN}总包数:${NC} $total_packages"
    else
        echo -e "${RED}❌ 依赖安装失败${NC}"
        echo -e "${YELLOW}建议:${NC}"
        echo "  1. 检查网络连接"
        echo "  2. 检查requirements.txt格式"
        echo "  3. 尝试单个安装: pip install <package>"
        return 1
    fi
}

# 创建示例requirements.txt
create_sample_requirements() {
    cat > requirements.txt << 'EOF'
# 核心依赖
fastapi>=0.104.0
uvicorn[standard]>=0.24.0
pydantic>=2.4.0

# 数据处理
pandas>=2.1.0
numpy>=1.24.0
scikit-learn>=1.3.0

# 数据库
sqlalchemy>=2.0.0
alembic>=1.12.0
psycopg2-binary>=2.9.0  # PostgreSQL
# mysql-connector-python>=8.0.0  # MySQL
# pymongo>=4.5.0  # MongoDB

# 异步支持
httpx>=0.25.0
aiofiles>=23.0.0

# 配置管理
python-dotenv>=1.0.0
pydantic-settings>=2.0.0

# 日志
structlog>=23.0.0

# 测试
pytest>=7.4.0
pytest-asyncio>=0.21.0
pytest-cov>=4.1.0

# 代码质量
black>=23.0.0
ruff>=0.1.0
mypy>=1.6.0
pre-commit>=3.5.0

# 开发工具
jupyter>=1.0.0
ipython>=8.0.0
ipdb>=0.13.0

# API文档
python-multipart>=0.0.6
email-validator>=2.0.0
EOF
    
    echo -e "${GREEN}✅ 已创建示例requirements.txt${NC}"
    echo -e "${CYAN}请根据实际需求修改依赖${NC}"
}

# 查看状态
show_status() {
    echo -e "${BLUE}📊 虚拟环境状态检查${NC}"
    echo "=============================="
    
    # 显示路径信息
    echo -e "${CYAN}路径信息:${NC}"
    echo "  脚本位置: $SCRIPT_DIR"
    echo "  项目路径: $PROJECT_PATH"
    echo "  虚拟环境: $VENV_DIR"
    
    # 检查项目目录
    if [ ! -d "$PROJECT_PATH" ]; then
        echo -e "${RED}❌ 项目目录不存在${NC}"
        return 1
    fi
    
    echo -e "${GREEN}✅ 项目目录存在${NC}"
    
    # 检查虚拟环境目录
    if [ -d "$VENV_DIR" ]; then
        echo -e "${GREEN}✅ 虚拟环境目录存在${NC}"
        
        # 检查激活脚本
        if [ -f "$VENV_DIR/Scripts/activate" ]; then
            echo -e "${CYAN}激活脚本:${NC} $VENV_DIR/Scripts/activate (Windows)"
        elif [ -f "$VENV_DIR/bin/activate" ]; then
            echo -e "${CYAN}激活脚本:${NC} $VENV_DIR/bin/activate (Linux/Mac)"
        fi
        
        # 检查创建时间
        if command -v stat &> /dev/null; then
            created=$(stat -c %y "$VENV_DIR" 2>/dev/null || echo "未知")
            echo -e "${CYAN}创建时间:${NC} $created"
        fi
        
        # 检查大小
        if command -v du &> /dev/null; then
            size=$(du -sh "$VENV_DIR" 2>/dev/null | cut -f1)
            echo -e "${CYAN}目录大小:${NC} $size"
        fi
    else
        echo -e "${YELLOW}⚠️  虚拟环境目录不存在${NC}"
    fi
    
    # 检查当前是否在虚拟环境中
    echo ""
    echo -e "${CYAN}当前环境状态:${NC}"
    if [[ -n "$VIRTUAL_ENV" ]]; then
        echo -e "${GREEN}✅ 虚拟环境已激活${NC}"
        echo -e "${CYAN}  环境路径:${NC} $VIRTUAL_ENV"
        
        if command -v python &> /dev/null; then
            echo -e "${CYAN}  Python路径:${NC} $(which python)"
            echo -e "${CYAN}  Python版本:${NC} $(python --version 2>&1)"
            
            # 显示安装的包数量
            PACKAGE_COUNT=$(python -m pip list --format=freeze 2>/dev/null | wc -l)
            echo -e "${CYAN}  已安装包:${NC} $PACKAGE_COUNT 个"
            
            # 显示关键包状态
            echo ""
            echo -e "${CYAN}关键包状态:${NC}"
            check_package "fastapi" "FastAPI框架"
            check_package "uvicorn" "ASGI服务器"
            check_package "pandas" "数据分析"
            check_package "numpy" "数值计算"
            check_package "pytest" "测试框架"
        fi
    else
        echo -e "${YELLOW}⚠️  当前不在虚拟环境中${NC}"
        if command -v python &> /dev/null; then
            echo -e "${CYAN}  系统Python:${NC} $(which python)"
            echo -e "${CYAN}  系统Python版本:${NC} $(python --version 2>&1)"
        fi
    fi
    
    # 检查requirements.txt
    if [ -f "$PROJECT_PATH/requirements.txt" ]; then
        echo ""
        echo -e "${CYAN}依赖文件:${NC}"
        echo -e "${CYAN}  路径:${NC} $PROJECT_PATH/requirements.txt"
        if [ -s "$PROJECT_PATH/requirements.txt" ]; then
            DEP_COUNT=$(grep -v '^#' "$PROJECT_PATH/requirements.txt" | grep -v '^$' | wc -l)
            echo -e "${CYAN}  有效依赖数量:${NC} $DEP_COUNT"
        else
            echo -e "${YELLOW}⚠️  requirements.txt为空${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  未找到requirements.txt${NC}"
    fi
    
    # VSCode集成检查
    echo ""
    echo -e "${CYAN}VSCode集成:${NC}"
    if [ -f "$SCRIPT_DIR/../.vscode/settings.json" ]; then
        echo -e "${GREEN}✅ VSCode配置存在${NC}"
        
        # 检查Python解释器配置
        if grep -q "project/venv" "$SCRIPT_DIR/../.vscode/settings.json"; then
            echo -e "${GREEN}✅ Python解释器配置正确${NC}"
        else
            echo -e "${YELLOW}⚠️  Python解释器可能未配置${NC}"
        fi
    else
        echo -e "${YELLOW}⚠️  VSCode配置不存在${NC}"
        echo "运行: $0 vscode-setup 进行配置"
    fi
}

# 检查包状态
check_package() {
    local package=$1
    local description=$2
    
    if python -c "import $package" 2>/dev/null; then
        version=$(python -c "import $package; print(getattr($package, '__version__', '已安装'))" 2>/dev/null || echo "已安装")
        echo -e "  ✅ ${package}: ${version} (${description})"
    else
        echo -e "  ❌ ${package}: 未安装 (${description})"
    fi
}

# 删除虚拟环境
remove_venv() {
    echo -e "${BLUE}🗑️  删除虚拟环境${NC}"
    echo "=============================="
    
    # 检查项目目录
    if ! check_project_dir; then
        return 1
    fi
    
    if [ -d "$VENV_DIR" ]; then
        echo -e "${CYAN}虚拟环境路径:${NC} $VENV_DIR"
        
        # 检查是否在虚拟环境中
        if [[ -n "$VIRTUAL_ENV" ]] && [[ "$VIRTUAL_ENV" == *"$VENV_DIR"* ]]; then
            echo -e "${RED}❌ 无法删除当前激活的虚拟环境${NC}"
            echo -e "${YELLOW}请先退出虚拟环境: $0 deactivate${NC}"
            return 1
        fi
        
        # 检查是否有强制选项
        local force_option=false
        for arg in "$@"; do
            if [ "$arg" = "--force" ]; then
                force_option=true
                break
            fi
        done
        
        if [ "$force_option" = true ]; then
            echo -e "${YELLOW}强制删除虚拟环境...${NC}"
            rm -rf "$VENV_DIR"
            echo -e "${GREEN}✅ 虚拟环境已删除${NC}"
        else
            echo -e "${YELLOW}⚠️  确认删除虚拟环境？(y/N):${NC}"
            read -n 1 -r
            echo
            if [[ $REPLY =~ ^[Yy]$ ]]; then
                echo "删除虚拟环境..."
                rm -rf "$VENV_DIR"
                echo -e "${GREEN}✅ 虚拟环境已删除${NC}"
            else
                echo -e "${YELLOW}⚠️  取消删除${NC}"
            fi
        fi
    else
        echo -e "${YELLOW}⚠️  虚拟环境不存在${NC}"
    fi
}

# 更新依赖
update_deps() {
    echo -e "${BLUE}🔄 更新项目依赖${NC}"
    echo "=============================="
    
    # 先激活虚拟环境
    activate_venv
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    
    # 升级pip
    echo -e "${CYAN}升级pip...${NC}"
    python -m pip install --upgrade pip
    
    # 更新所有包
    echo -e "${CYAN}更新所有包...${NC}"
    
    local quiet_option=false
    for arg in "$@"; do
        if [ "$arg" = "--quiet" ]; then
            quiet_option=true
            break
        fi
    done
    
    if [ "$quiet_option" = true ]; then
        python -m pip list --outdated --format=freeze | grep -v '^\-e' | cut -d = -f 1 | xargs -n1 python -m pip install -U -q
    else
        python -m pip list --outdated --format=freeze | grep -v '^\-e' | cut -d = -f 1 | xargs -n1 python -m pip install -U
    fi
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 依赖更新完成${NC}"
        
        # 冻结依赖到requirements.txt
        echo -e "${CYAN}更新requirements.txt...${NC}"
        python -m pip freeze > requirements.txt
        
        # 显示更新后的包
        echo -e "${CYAN}更新后的包:${NC}"
        python -m pip list | head -20
    else
        echo -e "${RED}❌ 依赖更新失败${NC}"
        return 1
    fi
}

# 冻结依赖
freeze_deps() {
    echo -e "${BLUE}❄️  冻结依赖到requirements.txt${NC}"
    echo "=============================="
    
    # 先激活虚拟环境
    activate_venv
    
    if [ $? -ne 0 ]; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    
    if [ -f "requirements.txt" ]; then
        # 备份原文件
        cp requirements.txt "requirements.txt.backup.$(date +%Y%m%d_%H%M%S)"
        echo -e "${CYAN}已备份原文件${NC}"
    fi
    
    # 冻结依赖
    echo -e "${CYAN}冻结依赖...${NC}"
    python -m pip freeze > requirements.txt
    
    # 统计依赖数量
    DEP_COUNT=$(wc -l < requirements.txt)
    echo -e "${GREEN}✅ 已冻结 $DEP_COUNT 个依赖到 requirements.txt${NC}"
    
    # 显示前几个依赖
    echo -e "${CYAN}前10个依赖:${NC}"
    head -10 requirements.txt | while IFS= read -r line; do
        echo "  $line"
    done
}

# 清理缓存
clean_cache() {
    echo -e "${BLUE}🧹 清理Python缓存文件${NC}"
    echo "=============================="
    
    # 检查项目目录
    if ! check_project_dir; then
        return 1
    fi
    
    # 进入项目目录
    if ! enter_project_dir; then
        return 1
    fi
    
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    
    # 查找并删除缓存文件
    echo -e "${CYAN}查找缓存文件...${NC}"
    
    # 要清理的目录和文件模式
    local patterns=(
        "__pycache__"
        "*.pyc"
        "*.pyo"
        "*.pyd"
        ".pytest_cache"
        ".mypy_cache"
        ".ruff_cache"
        ".coverage"
        "htmlcov"
        "dist"
        "build"
        "*.egg-info"
        ".eggs"
    )
    
    local total_size=0
    local file_count=0
    
    for pattern in "${patterns[@]}"; do
        # 使用find命令查找文件并计算大小
        while IFS= read -r file; do
            if [ -n "$file" ]; then
                size=$(du -sb "$file" 2>/dev/null | cut -f1)
                total_size=$((total_size + size))
                file_count=$((file_count + 1))
            fi
        done < <(find . -name "$pattern" -type d -o -name "$pattern" 2>/dev/null)
    done
    
    if [ $file_count -eq 0 ]; then
        echo -e "${GREEN}✅ 没有找到缓存文件${NC}"
        return 0
    fi
    
    # 显示将要删除的文件
    echo -e "${CYAN}找到 $file_count 个缓存文件/目录，总大小: $(numfmt --to=iec $total_size)${NC}"
    
    # 检查是否有强制选项
    local force_option=false
    for arg in "$@"; do
        if [ "$arg" = "--force" ]; then
            force_option=true
            break
        fi
    done
    
    if [ "$force_option" = true ]; then
        echo -e "${YELLOW}强制清理缓存...${NC}"
    else
        echo -e "${YELLOW}确认清理缓存？(y/N):${NC}"
        read -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            echo -e "${YELLOW}⚠️  取消清理${NC}"
            return 0
        fi
    fi
    
    # 执行清理
    echo -e "${CYAN}正在清理...${NC}"
    for pattern in "${patterns[@]}"; do
        find . -name "$pattern" -type d -exec rm -rf {} + 2>/dev/null
        find . -name "$pattern" -exec rm -f {} + 2>/dev/null
    done
    
    echo -e "${GREEN}✅ 缓存清理完成${NC}"
    echo -e "${CYAN}释放空间: $(numfmt --to=iec $total_size)${NC}"
}

# VSCode设置
setup_vscode() {
    echo -e "${BLUE}⚙️  设置VSCode配置${NC}"
    echo "=============================="
    
    # 获取工作区目录
    WORKSPACE="$(dirname "$SCRIPT_DIR")"
    VSCODE_DIR="$WORKSPACE/.vscode"
    
    echo -e "${CYAN}工作区:${NC} $WORKSPACE"
    echo -e "${CYAN}VSCode配置目录:${NC} $VSCODE_DIR"
    
    # 创建.vscode目录
    mkdir -p "$VSCODE_DIR"
    
    # 创建settings.json
    echo -e "${CYAN}创建settings.json...${NC}"
    cat > "$VSCODE_DIR/settings.json" << 'EOF'
{
    // Python配置
    "python.defaultInterpreterPath": "${workspaceFolder}/project/venv/Scripts/python.exe",
    "python.terminal.activateEnvironment": true,
    "python.terminal.activateEnvInCurrentTerminal": true,
    "python.venvPath": "${workspaceFolder}/project",
    "python.venvFolders": ["venv"],
    
    // 分析配置
    "python.analysis.extraPaths": [
        "${workspaceFolder}/project/src"
    ],
    "python.analysis.autoImportCompletions": true,
    "python.analysis.typeCheckingMode": "basic",
    
    // 测试配置
    "python.testing.pytestEnabled": true,
    "python.testing.unittestEnabled": false,
    "python.testing.pytestPath": "${workspaceFolder}/project/venv/Scripts/pytest.exe",
    "python.testing.pytestArgs": [
        "src/tests",
        "-v",
        "--tb=short"
    ],
    
    // 终端配置
    "terminal.integrated.defaultProfile.windows": "Git Bash",
    "terminal.integrated.profiles.windows": {
        "Git Bash": {
            "path": "C:\\Program Files\\Git\\bin\\bash.exe",
            "args": [
                "--login",
                "-i",
                "-c",
                "source '${workspaceFolder}/scripts/vscode-activate.sh'"
            ],
            "icon": "terminal-bash"
        },
        "PowerShell": {
            "source": "PowerShell",
            "icon": "terminal-powershell",
            "args": [
                "-NoExit",
                "-Command",
                ". '${workspaceFolder}/scripts/vscode-activate.ps1'"
            ]
        }
    },
    
    // 文件排除
    "files.exclude": {
        "**/__pycache__": true,
        "**/.pytest_cache": true,
        "**/.coverage": true,
        "**/*.pyc": true
    },
    
    // Python文件特定设置
    "[python]": {
        "editor.formatOnSave": true,
        "editor.codeActionsOnSave": {
            "source.organizeImports": "explicit"
        },
        "editor.defaultFormatter": "ms-python.black-formatter"
    },
    
    // 其他设置
    "editor.rulers": [88, 120],
    "files.autoSave": "afterDelay"
}
EOF
    echo -e "${GREEN}✅ settings.json 已创建${NC}"
    
    # 创建tasks.json
    echo -e "${CYAN}创建tasks.json...${NC}"
    cat > "$VSCODE_DIR/tasks.json" << 'EOF'
{
    "version": "2.0.0",
    "tasks": [
        {
            "label": "activate-venv",
            "type": "shell",
            "command": "${workspaceFolder}/scripts/venv-manager.sh vscode-activate",
            "group": {
                "kind": "build",
                "isDefault": false
            },
            "presentation": {
                "reveal": "always",
                "panel": "shared",
                "close": true
            },
            "problemMatcher": []
        },
        {
            "label": "setup-environment",
            "type": "shell",
            "command": "${workspaceFolder}/scripts/venv-manager.sh create && ${workspaceFolder}/scripts/venv-manager.sh install",
            "group": {
                "kind": "build",
                "isDefault": false
            }
        }
    ]
}
EOF
    echo -e "${GREEN}✅ tasks.json 已创建${NC}"
    
    # 创建launch.json
    echo -e "${CYAN}创建launch.json...${NC}"
    cat > "$VSCODE_DIR/launch.json" << 'EOF'
{
    "version": "0.2.0",
    "configurations": [
        {
            "name": "Python: Current File",
            "type": "python",
            "request": "launch",
            "program": "${file}",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}/project",
            "justMyCode": true,
            "env": {
                "PYTHONPATH": "${workspaceFolder}/project/src"
            },
            "preLaunchTask": "activate-venv"
        },
        {
            "name": "Python: Main Program",
            "type": "python",
            "request": "launch",
            "program": "${workspaceFolder}/project/main.py",
            "console": "integratedTerminal",
            "cwd": "${workspaceFolder}/project",
            "justMyCode": true,
            "env": {
                "PYTHONPATH": "${workspaceFolder}/project/src"
            },
            "preLaunchTask": "activate-venv"
        }
    ]
}
EOF
    echo -e "${GREEN}✅ launch.json 已创建${NC}"
    
    # 创建extensions.json
    echo -e "${CYAN}创建extensions.json...${NC}"
    cat > "$VSCODE_DIR/extensions.json" << 'EOF'
{
    "recommendations": [
        "ms-python.python",
        "ms-python.vscode-pylance",
        "ms-python.black-formatter",
        "charliermarsh.ruff",
        "ms-toolsai.jupyter",
        "GitHub.copilot",
        "GitHub.copilot-chat"
    ]
}
EOF
    echo -e "${GREEN}✅ extensions.json 已创建${NC}"
    
    echo ""
    echo -e "${GREEN}🎉 VSCode配置完成！${NC}"
    echo -e "${CYAN}下一步:${NC}"
    echo "  1. 重启VSCode"
    echo "  2. 安装推荐的扩展"
    echo "  3. 按 F5 开始调试"
}

# VSCode专用激活（用于任务）
vscode_activate() {
    echo -e "${BLUE}🔧 VSCode任务专用激活${NC}"
    echo "=============================="
    
    # 设置错误时退出
    set -e
    
    # 获取VSCode工作区
    if [ -n "$VSCODE_WORKSPACE" ]; then
        WORKSPACE="$VSCODE_WORKSPACE"
    elif [ -n "$WORKSPACE_FOLDER" ]; then
        WORKSPACE="$WORKSPACE_FOLDER"
    else
        WORKSPACE="$(dirname "$SCRIPT_DIR")"
    fi
    
    echo -e "${CYAN}VSCode工作区:${NC} $WORKSPACE"
    
    PROJECT_PATH="$WORKSPACE/project"
    VENV_PATH="$PROJECT_PATH/venv"
    
    # 检查项目目录
    if [ ! -d "$PROJECT_PATH" ]; then
        echo -e "${RED}❌ 项目目录不存在: $PROJECT_PATH${NC}"
        exit 1
    fi
    
    echo -e "${GREEN}✅ 项目目录存在${NC}"
    
    # 检查虚拟环境
    if [ ! -d "$VENV_PATH" ]; then
        echo -e "${RED}❌ 虚拟环境不存在: $VENV_PATH${NC}"
        echo "请先运行: $0 create"
        exit 1
    fi
    
    echo -e "${GREEN}✅ 虚拟环境存在${NC}"
    
    # 进入项目目录
    cd "$PROJECT_PATH"
    echo -e "${CYAN}当前目录:${NC} $(pwd)"
    
    # 激活虚拟环境
    if [ -f "venv/Scripts/activate" ]; then
        source "venv/Scripts/activate"
        echo -e "${GREEN}✅ 虚拟环境已激活${NC}"
    elif [ -f "venv/bin/activate" ]; then
        source "venv/bin/activate"
        echo -e "${GREEN}✅ 虚拟环境已激活${NC}"
    else
        echo -e "${RED}❌ 找不到激活脚本${NC}"
        exit 1
    fi
    
    # 显示环境信息
    echo -e "${CYAN}Python信息:${NC}"
    echo "  版本: $(python --version 2>&1)"
    echo "  路径: $(which python)"
    
    # 设置PYTHONPATH
    export PYTHONPATH="$(pwd)/src:$PYTHONPATH"
    echo -e "${CYAN}PYTHONPATH:${NC} $(pwd)/src"
    
    echo -e "${GREEN}✅ VSCode任务激活完成${NC}"
}

# 主逻辑
main() {
    local command="$1"
    shift
    
    case "$command" in
        "create")
            create_venv "$@"
            ;;
        "activate")
            activate_venv "$@"
            ;;
        "deactivate")
            deactivate_venv "$@"
            ;;
        "install")
            install_deps "$@"
            ;;
        "status")
            show_status "$@"
            ;;
        "check")
            check_python "$@"
            ;;
        "remove")
            remove_venv "$@"
            ;;
        "update")
            update_deps "$@"
            ;;
        "freeze")
            freeze_deps "$@"
            ;;
        "clean")
            clean_cache "$@"
            ;;
        "vscode-setup")
            setup_vscode "$@"
            ;;
        "vscode-activate")
            vscode_activate "$@"
            ;;
        "help"|"--help"|"-h"|"")
            show_help
            ;;
        *)
            echo -e "${RED}❌ 未知命令: $command${NC}"
            show_help
            exit 1
            ;;
    esac
}

# 运行主函数
main "$@"