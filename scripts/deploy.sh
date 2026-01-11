#!/bin/bash
# Git Bash专用部署检查脚本（适配新项目结构）

echo "🚀 部署检查脚本 (Git Bash)"
echo "========================"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
NC='\033[0m'

# 项目根目录
PROJECT_ROOT="project"

# 检查项目目录
check_project_dir() {
    echo -e "${CYAN}🔍 检查项目目录结构...${NC}"
    
    if [ ! -d "$PROJECT_ROOT" ]; then
        echo -e "${RED}❌ 项目目录 '$PROJECT_ROOT' 不存在${NC}"
        echo "当前目录结构："
        ls -la
        echo ""
        echo "请确保脚本在项目根目录运行"
        exit 1
    fi
    
    if [ ! -f "$PROJECT_ROOT/main.py" ]; then
        echo -e "${YELLOW}⚠️  未找到 $PROJECT_ROOT/main.py${NC}"
    else
        echo -e "${GREEN}✅ 项目目录结构正确${NC}"
    fi
    
    # 进入项目目录
    cd "$PROJECT_ROOT" || {
        echo -e "${RED}❌ 无法进入项目目录${NC}"
        exit 1
    }
    
    echo -e "当前工作目录: $(pwd)"
}

# 检查虚拟环境
check_venv() {
    echo -e "${CYAN}🔍 检查Python虚拟环境...${NC}"
    
    # 检查是否在虚拟环境中
    if [[ -n "$VIRTUAL_ENV" ]]; then
        echo -e "${GREEN}✅ 已在虚拟环境中: $VIRTUAL_ENV${NC}"
        return 0
    fi
    
    # 检查是否存在venv目录（在项目目录内）
    if [ -d "venv" ]; then
        echo -e "${YELLOW}⚠️  检测到venv目录但未激活${NC}"
        read -p "是否激活虚拟环境？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            if [ -f "venv/Scripts/activate" ]; then
                source venv/Scripts/activate
                echo -e "${GREEN}✅ 虚拟环境已激活${NC}"
                return 0
            elif [ -f "venv/bin/activate" ]; then
                source venv/bin/activate
                echo -e "${GREEN}✅ 虚拟环境已激活${NC}"
                return 0
            else
                echo -e "${RED}❌ 找不到activate脚本${NC}"
                return 1
            fi
        fi
    else
        echo -e "${YELLOW}⚠️  未找到虚拟环境${NC}"
        read -p "是否创建虚拟环境？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            python -m venv venv
            if [ $? -eq 0 ]; then
                if [ -f "venv/Scripts/activate" ]; then
                    source venv/Scripts/activate
                    echo -e "${GREEN}✅ 虚拟环境创建并激活${NC}"
                    return 0
                else
                    echo -e "${YELLOW}⚠️  虚拟环境创建成功，但找不到激活脚本${NC}"
                    return 1
                fi
            else
                echo -e "${RED}❌ 虚拟环境创建失败${NC}"
                return 1
            fi
        fi
    fi
    
    echo -e "${YELLOW}⚠️  将在系统Python中安装依赖${NC}"
    return 0
}

# 检查工具
check_tool() {
    local tool=$1
    local name=$2
    
    if command -v $tool &> /dev/null; then
        echo -e "${GREEN}✅ $name: 已安装${NC}"
        return 0
    else
        echo -e "${RED}❌ $name: 未安装${NC}"
        return 1
    fi
}

# 检查Python环境
check_python() {
    echo -e "${CYAN}🐍 检查Python环境...${NC}"
    
    if ! command -v python &> /dev/null; then
        if command -v python3 &> /dev/null; then
            PYTHON_CMD="python3"
            echo -e "${YELLOW}⚠️  使用python3作为python${NC}"
        else
            echo -e "${RED}❌ Python未安装${NC}"
            echo "请安装Python 3.10+ 并确保在PATH中"
            return 1
        fi
    else
        PYTHON_CMD="python"
    fi
    
    local version=$($PYTHON_CMD --version 2>&1)
    echo -e "${GREEN}✅ $version${NC}"
    
    # 显示Python路径
    local python_path=$(which $PYTHON_CMD)
    echo -e "${CYAN}   路径: $python_path${NC}"
    
    # 检查Python版本是否满足要求
    $PYTHON_CMD -c "
import sys
if sys.version_info >= (3, 10):
    print('${GREEN}✅ Python版本 >= 3.10${NC}')
else:
    print('${RED}❌ Python版本过低 (< 3.10)${NC}')
    sys.exit(1)
" || return 1
    
    return 0
}

# 安装依赖
install_deps() {
    echo -e "${CYAN}📦 安装Python依赖...${NC}"
    
    if [ ! -f "requirements.txt" ]; then
        echo -e "${YELLOW}⚠️  未找到requirements.txt${NC}"
        echo "当前目录: $(pwd)"
        ls -la *.txt 2>/dev/null || echo "无txt文件"
        return 0
    fi
    
    # 显示当前Python路径
    echo -e "${CYAN}   使用Python: $(which $PYTHON_CMD)${NC}"
    
    echo "升级pip..."
    $PYTHON_CMD -m pip install --upgrade pip
    
    echo "安装依赖..."
    $PYTHON_CMD -m pip install -r requirements.txt
    
    if [ $? -eq 0 ]; then
        echo -e "${GREEN}✅ 依赖安装完成${NC}"
        
        # 显示安装的关键包
        echo -e "${CYAN}📊 已安装的关键包:${NC}"
        $PYTHON_CMD -m pip list | grep -E "(fastapi|uvicorn|pandas|numpy|scikit-learn|sqlalchemy|pydantic)" || echo "未找到关键包"
    else
        echo -e "${RED}❌ 依赖安装失败${NC}"
        return 1
    fi
}

# 检查配置文件
check_config() {
    echo -e "${CYAN}⚙️  检查配置文件...${NC}"
    
    if [ -f ".env.example" ] && [ ! -f ".env" ]; then
        echo -e "${YELLOW}⚠️  发现.env.example但缺少.env文件${NC}"
        read -p "是否从.env.example创建.env文件？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            cp .env.example .env
            echo -e "${GREEN}✅ .env文件已创建${NC}"
            echo "请编辑 .env 文件配置实际环境变量"
        fi
    fi
    
    if [ -f "config.example.py" ] && [ ! -f "config.py" ]; then
        echo -e "${YELLOW}⚠️  发现config.example.py但缺少config.py文件${NC}"
        read -p "是否从config.example.py创建config.py文件？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            cp config.example.py config.py
            echo -e "${GREEN}✅ config.py文件已创建${NC}"
            echo "请编辑 config.py 文件配置应用设置"
        fi
    fi
}

# 运行基本测试
run_basic_tests() {
    echo -e "${CYAN}🧪 运行基本测试...${NC}"
    
    # 检查测试目录是否存在
    if [ ! -d "src/tests" ]; then
        echo -e "${YELLOW}⚠️  测试目录不存在，跳过测试${NC}"
        return 0
    fi
    
    # 安装pytest如果不存在
    if ! $PYTHON_CMD -m pytest --version &> /dev/null; then
        echo "安装pytest..."
        $PYTHON_CMD -m pip install pytest pytest-asyncio -q
    fi
    
    # 运行单元测试
    if [ -d "src/tests/unit" ]; then
        echo "运行单元测试..."
        $PYTHON_CMD -m pytest src/tests/unit/ -v --tb=short || echo -e "${YELLOW}⚠️  单元测试失败${NC}"
    fi
}

# 检查Docker
check_docker() {
    echo -e "${CYAN}🐳 检查Docker环境...${NC}"
    
    if ! command -v docker &> /dev/null; then
        echo -e "${YELLOW}⚠️  Docker未安装，跳过容器化检查${NC}"
        echo "如需Docker支持，请安装Docker Desktop for Windows"
        return 0
    fi
    
    echo -e "${GREEN}✅ Docker已安装: $(docker --version)${NC}"
    
    # 检查Docker服务状态
    if docker info &> /dev/null; then
        echo -e "${GREEN}✅ Docker守护进程正在运行${NC}"
    else
        echo -e "${RED}❌ Docker守护进程未运行${NC}"
        return 0
    fi
    
    # 如果存在Dockerfile，显示构建命令
    if [ -f "Dockerfile" ]; then
        echo ""
        echo -e "${CYAN}🐳 Docker构建命令:${NC}"
        echo "  docker build -t ireso-mvp:latest ."
        echo "  # 或者使用docker-compose（如果存在）"
        if [ -f "docker-compose.yml" ]; then
            echo "  docker-compose up -d"
        fi
        echo ""
    fi
}

# 检查核心模块
check_core_modules() {
    echo -e "${CYAN}🔧 检查核心模块...${NC}"
    
    local modules=("src/api" "src/core" "src/data" "src/db" "src/forecasting" "src/optimization" "src/services")
    local all_exist=true
    
    for module in "${modules[@]}"; do
        if [ -d "$module" ]; then
            echo -e "${GREEN}  ✅ $module 存在${NC}"
        else
            echo -e "${RED}  ❌ $module 缺失${NC}"
            all_exist=false
        fi
    done
    
    if [ "$all_exist" = true ]; then
        echo -e "${GREEN}✅ 所有核心模块都存在${NC}"
    else
        echo -e "${YELLOW}⚠️  部分核心模块缺失${NC}"
    fi
}

# 显示启动选项
show_startup_options() {
    echo ""
    echo -e "${CYAN}🚀 启动选项:${NC}"
    echo "========================"
    
    if [ -f "main.py" ]; then
        echo "1. 运行主程序: $PYTHON_CMD main.py --help"
    fi
    
    # 检查是否有API服务器
    if [ -f "src/api/main.py" ] || [ -f "src/api/server.py" ]; then
        API_FILE=$(find src/api -name "*.py" -type f | grep -E "(main|server|app)" | head -1)
        if [ -n "$API_FILE" ]; then
            echo "2. 启动API服务: $PYTHON_CMD $API_FILE"
        fi
    fi
    
    # 检查脚本
    if [ -d "src/scripts" ]; then
        echo "3. 可用脚本:"
        for script in src/scripts/*.py; do
            if [ -f "$script" ]; then
                script_name=$(basename "$script")
                echo "   - $script_name: $PYTHON_CMD $script --help"
            fi
        done
    fi
    
    echo "4. 运行完整测试: $PYTHON_CMD -m pytest src/tests/ -v"
}

# 主函数
main() {
    echo -e "${CYAN}开始部署检查...${NC}"
    echo ""
    
    # 0. 检查并进入项目目录
    check_project_dir
    
    # 1. 检查基础工具
    echo -e "${CYAN}🛠️  基础工具检查:${NC}"
    check_tool git "Git"
    
    # 2. 检查Python环境
    if ! check_python; then
        exit 1
    fi
    
    # 3. 检查虚拟环境
    check_venv
    
    # 4. 检查配置文件
    check_config
    
    # 5. 安装依赖
    if ! install_deps; then
        echo -e "${YELLOW}⚠️  依赖安装存在问题，继续检查...${NC}"
    fi
    
    echo ""
    echo -e "${CYAN}🧪 测试阶段${NC}"
    echo "========================"
    
    # 6. 检查核心模块
    check_core_modules
    
    # 7. 运行测试
    run_basic_tests
    
    echo ""
    echo -e "${CYAN}🔧 环境检查${NC}"
    echo "========================"
    
    # 8. 检查Docker
    check_docker
    
    echo ""
    echo -e "${CYAN}📋 部署总结${NC}"
    echo "========================"
    
    # 显示当前环境状态
    echo -e "${GREEN}✅ 部署检查完成！${NC}"
    echo ""
    echo -e "${CYAN}📋 当前环境状态:${NC}"
    if [[ -n "$VIRTUAL_ENV" ]]; then
        echo -e "  Python环境: 虚拟环境 ($(basename $VIRTUAL_ENV))"
    else
        echo -e "  Python环境: 系统环境"
    fi
    echo "  Python路径: $(which $PYTHON_CMD)"
    echo "  工作目录: $(pwd)"
    
    # 显示启动选项
    show_startup_options
    
    echo ""
    echo -e "${YELLOW}💡 下一步建议:${NC}"
    echo "1. 配置环境变量: 编辑 .env 文件"
    echo "2. 配置应用设置: 编辑 config.py 文件"
    echo "3. 运行数据管道: $PYTHON_CMD src/scripts/data_pipeline.py"
    echo "4. 训练模型: $PYTHON_CMD src/scripts/train_models.py"
    
    echo ""
    read -p "是否要运行主程序测试？(y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]] && [ -f "main.py" ]; then
        echo -e "${CYAN}🚀 运行主程序测试...${NC}"
        echo "按 Ctrl+C 停止"
        $PYTHON_CMD main.py --help
    fi
}

# 运行主函数
main "$@"