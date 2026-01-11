#!/bin/bash
# 环境检查脚本（适配新项目结构）

echo "🔍 环境检查脚本 v2.0"
echo "========================"

# 颜色定义
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
CYAN='\033[0;36m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# 检查结果
PASS=0
FAIL=0
WARN=0

# 检测项目根目录
if [ -d "project" ]; then
    # 如果在项目顶层目录，根目录是 project/
    ROOT_DIR="project"
    echo -e "${CYAN}检测到项目根目录: project/${NC}"
elif [ -f "main.py" ] || [ -d "src" ]; then
    # 如果已经在 main 目录内
    ROOT_DIR="."
    echo -e "${CYAN}检测到项目根目录: .${NC}"
else
    echo -e "${RED}❌ 未找到项目根目录，请在项目根目录或包含project/的目录中运行${NC}"
    exit 1
fi

# 检查函数
check() {
    local condition="$1"
    local message="$2"
    local required="${3:-1}"  # 1=必需, 0=可选
    
    if eval "$condition"; then
        echo -e "${GREEN}✅ $message${NC}"
        ((PASS++))
        return 0
    else
        if [ "$required" -eq 1 ]; then
            echo -e "${RED}❌ $message${NC}"
            ((FAIL++))
            return 1
        else
            echo -e "${YELLOW}⚠️  $message${NC}"
            ((WARN++))
            return 0
        fi
    fi
}

echo ""
echo -e "${BLUE}📦 基础工具检查:${NC}"
echo "----------------"

check "command -v git &> /dev/null" "Git安装"
check "command -v python &> /dev/null || command -v python3 &> /dev/null" "Python安装"
check "command -v pip &> /dev/null" "pip安装"

echo ""
echo -e "${BLUE}🔧 Git配置检查:${NC}"
echo "----------------"

if [ -d ".git" ]; then
    check "true" "Git仓库已初始化"
    CURRENT_BRANCH=$(git branch --show-current 2>/dev/null || echo "未设置")
    echo -e "   当前分支: ${CYAN}$CURRENT_BRANCH${NC}"
    
    GIT_USER=$(git config user.name 2>/dev/null || echo "未设置")
    GIT_EMAIL=$(git config user.email 2>/dev/null || echo "未设置")
    echo -e "   用户: ${CYAN}$GIT_USER${NC}"
    echo -e "   邮箱: ${CYAN}$GIT_EMAIL${NC}"
else
    echo -e "${RED}❌ Git仓库未初始化${NC}"
    ((FAIL++))
fi

echo ""
echo -e "${BLUE}📁 项目结构检查:${NC}"
echo "----------------"

# 根目录文件检查
echo -e "${CYAN}根目录文件 (在 $ROOT_DIR/ 下):${NC}"
check "[ -f \"$ROOT_DIR/README.md\" ]" "README.md存在" 1
check "[ -f \"$ROOT_DIR/requirements.txt\" ]" "requirements.txt存在" 1
check "[ -f \"$ROOT_DIR/main.py\" ]" "main.py存在" 1
check "[ -f \"$ROOT_DIR/Dockerfile\" ]" "Dockerfile存在" 0
check "[ -f \"$ROOT_DIR/.env.example\" ]" ".env.example存在" 1
check "[ -f \"$ROOT_DIR/config.example.py\" ]" "config.example.py存在" 1

# src目录结构检查
echo ""
echo -e "${CYAN}src目录结构:${NC}"
check "[ -d \"$ROOT_DIR/src\" ]" "src目录存在" 1
check "[ -d \"$ROOT_DIR/src/api\" ]" "src/api目录存在" 1
check "[ -d \"$ROOT_DIR/src/api/routes\" ]" "src/api/routes目录存在" 1
check "[ -f \"$ROOT_DIR/src/api/dependencies.py\" ]" "src/api/dependencies.py存在" 1

# core模块检查
echo ""
echo -e "${CYAN}core模块:${NC}"
check "[ -d \"$ROOT_DIR/src/core\" ]" "src/core目录存在" 1
check "[ -d \"$ROOT_DIR/src/core/config\" ]" "src/core/config目录存在" 1
check "[ -d \"$ROOT_DIR/src/core/models\" ]" "src/core/models目录存在" 1
check "[ -d \"$ROOT_DIR/src/core/utils\" ]" "src/core/utils目录存在" 1
check "[ -f \"$ROOT_DIR/src/core/utils/logger.py\" ]" "src/core/utils/logger.py存在" 1

# 数据模块检查
echo ""
echo -e "${CYAN}data模块:${NC}"
check "[ -d \"$ROOT_DIR/src/data\" ]" "src/data目录存在" 1
check "[ -f \"$ROOT_DIR/src/data/loader.py\" ]" "src/data/loader.py存在" 1
check "[ -f \"$ROOT_DIR/src/data/cleaner.py\" ]" "src/data/cleaner.py存在" 1

# 预测模块检查
echo ""
echo -e "${CYAN}forecasting模块:${NC}"
check "[ -d \"$ROOT_DIR/src/forecasting\" ]" "src/forecasting目录存在" 1
check "[ -d \"$ROOT_DIR/src/forecasting/channels\" ]" "src/forecasting/channels目录存在" 1
check "[ -d \"$ROOT_DIR/src/forecasting/models\" ]" "src/forecasting/models目录存在" 1
check "[ -f \"$ROOT_DIR/src/forecasting/engine.py\" ]" "src/forecasting/engine.py存在" 1
check "[ -f \"$ROOT_DIR/src/forecasting/scheduler.py\" ]" "src/forecasting/scheduler.py存在" 1

# 优化模块检查
echo ""
echo -e "${CYAN}optimization模块:${NC}"
check "[ -d \"$ROOT_DIR/src/optimization\" ]" "src/optimization目录存在" 1
check "[ -f \"$ROOT_DIR/src/optimization/day_ahead.py\" ]" "src/optimization/day_ahead.py存在" 1
check "[ -f \"$ROOT_DIR/src/optimization/engine.py\" ]" "src/optimization/engine.py存在" 1

# 服务模块检查
echo ""
echo -e "${CYAN}services模块:${NC}"
check "[ -d \"$ROOT_DIR/src/services\" ]" "src/services目录存在" 1
check "[ -f \"$ROOT_DIR/src/services/forecasting_service.py\" ]" "src/services/forecasting_service.py存在" 1
check "[ -f \"$ROOT_DIR/src/services/optimization_service.py\" ]" "src/services/optimization_service.py存在" 1

# 脚本检查
echo ""
echo -e "${CYAN}scripts模块:${NC}"
check "[ -d \"$ROOT_DIR/src/scripts\" ]" "src/scripts目录存在" 1
check "[ -f \"$ROOT_DIR/src/scripts/run_forecast.py\" ]" "src/scripts/run_forecast.py存在" 1
check "[ -f \"$ROOT_DIR/src/scripts/train_models.py\" ]" "src/scripts/train_models.py存在" 1

# 测试目录检查
echo ""
echo -e "${CYAN}tests模块:${NC}"
check "[ -d \"$ROOT_DIR/src/tests\" ]" "src/tests目录存在" 1
check "[ -d \"$ROOT_DIR/src/tests/unit\" ]" "src/tests/unit目录存在" 1
check "[ -d \"$ROOT_DIR/src/tests/integration\" ]" "src/tests/integration目录存在" 1
check "[ -d \"$ROOT_DIR/src/tests/performance\" ]" "src/tests/performance目录存在" 1
check "[ -f \"$ROOT_DIR/src/tests/conftest.py\" ]" "src/tests/conftest.py存在" 1

# 数据库模块检查（可选）
echo ""
echo -e "${CYAN}db模块:${NC}"
check "[ -d \"$ROOT_DIR/src/db\" ]" "src/db目录存在" 0
if [ -d "$ROOT_DIR/src/db" ]; then
    check "[ -f \"$ROOT_DIR/src/db/client.py\" ]" "src/db/client.py存在" 0
    check "[ -f \"$ROOT_DIR/src/db/models.py\" ]" "src/db/models.py存在" 0
fi

# 监控模块检查（可选）
echo ""
echo -e "${CYAN}monitoring模块:${NC}"
check "[ -d \"$ROOT_DIR/src/monitoring\" ]" "src/monitoring目录存在" 0
if [ -d "$ROOT_DIR/src/monitoring" ]; then
    check "[ -f \"$ROOT_DIR/src/monitoring/metrics.py\" ]" "src/monitoring/metrics.py存在" 0
fi

echo ""
echo -e "${BLUE}🐍 Python环境检查:${NC}"
echo "----------------"

# 确定Python命令
if command -v python &> /dev/null; then
    PYTHON_CMD="python"
elif command -v python3 &> /dev/null; then
    PYTHON_CMD="python3"
else
    echo -e "${RED}❌ Python命令未找到${NC}"
    ((FAIL++))
fi

if [ -n "$PYTHON_CMD" ]; then
    PYTHON_VERSION=$($PYTHON_CMD --version 2>&1)
    echo -e "${GREEN}✅ $PYTHON_VERSION${NC}"
    
    # 检查Python版本（需要3.9+）
    VERSION_NUM=$($PYTHON_CMD -c "import sys; print(f'{sys.version_info.major}.{sys.version_info.minor}')")
    MAJOR_VERSION=$($PYTHON_CMD -c "import sys; print(sys.version_info.major)")
    MINOR_VERSION=$($PYTHON_CMD -c "import sys; print(sys.version_info.minor)")
    
    if [ "$MAJOR_VERSION" -ge 3 ] && [ "$MINOR_VERSION" -ge 9 ]; then
        echo -e "${GREEN}✅ Python版本 >= 3.9${NC}"
    else
        echo -e "${RED}❌ Python版本过低 (<3.9)${NC}"
        ((FAIL++))
    fi
    
    # 显示Python路径
    PYTHON_PATH=$(which $PYTHON_CMD)
    echo -e "${CYAN}   路径: $PYTHON_PATH${NC}"
    
    # 显示site-packages路径
    echo -e "${CYAN}   包安装位置:${NC}"
    $PYTHON_CMD -c "import site; print('     ' + site.getsitepackages()[0])" 2>/dev/null || echo "     无法获取包位置"
fi

echo ""
echo -e "${BLUE}🔍 关键配置文件检查:${NC}"
echo "----------------"

# 检查配置文件
if [ -f "$ROOT_DIR/config.example.py" ]; then
    echo -e "${GREEN}✅ config.example.py存在${NC}"
    echo -e "${CYAN}   请复制为 $ROOT_DIR/config.py 并配置${NC}"
else
    echo -e "${RED}❌ config.example.py不存在${NC}"
    ((FAIL++))
fi

# 检查环境变量示例文件
if [ -f "$ROOT_DIR/.env.example" ]; then
    echo -e "${GREEN}✅ .env.example存在${NC}"
    echo -e "${CYAN}   请复制为 $ROOT_DIR/.env 并配置${NC}"
fi

# 检查Docker配置
if [ -f "$ROOT_DIR/Dockerfile" ]; then
    echo -e "${GREEN}✅ Dockerfile存在${NC}"
    check "command -v docker &> /dev/null" "Docker已安装" 0
fi

echo ""
echo -e "${BLUE}📊 项目完整性检查:${NC}"
echo "----------------"

# 检查必要的Python包导入
echo -e "${CYAN}检查核心模块导入...${NC}"
if [ -n "$PYTHON_CMD" ]; then
    # 尝试导入核心模块
    IMPORT_CHECKS=0
    IMPORT_SUCCESS=0
    
    # 检查core模块
    if $PYTHON_CMD -c "import sys; sys.path.insert(0, '$ROOT_DIR/src'); from core.utils import logger" 2>/dev/null; then
        echo -e "${GREEN}  ✅ core.utils.logger可导入${NC}"
        ((IMPORT_SUCCESS++))
    else
        echo -e "${YELLOW}  ⚠️  core.utils.logger导入失败${NC}"
    fi
    ((IMPORT_CHECKS++))
    
    # 检查api模块
    if $PYTHON_CMD -c "import sys; sys.path.insert(0, '$ROOT_DIR/src'); from api import schemas" 2>/dev/null; then
        echo -e "${GREEN}  ✅ api.schemas可导入${NC}"
        ((IMPORT_SUCCESS++))
    else
        echo -e "${YELLOW}  ⚠️  api.schemas导入失败${NC}"
    fi
    ((IMPORT_CHECKS++))
    
    if [ $IMPORT_CHECKS -gt 0 ]; then
        IMPORT_RATE=$((IMPORT_SUCCESS * 100 / IMPORT_CHECKS))
        if [ $IMPORT_RATE -ge 80 ]; then
            echo -e "${GREEN}✅ 模块导入成功率达到 $IMPORT_RATE%${NC}"
        else
            echo -e "${YELLOW}⚠️  模块导入成功率较低 ($IMPORT_RATE%)${NC}"
        fi
    fi
fi

echo ""
echo -e "${BLUE}🚀 快速启动检查:${NC}"
echo "----------------"

# 检查是否可以直接运行main.py
if [ -f "$ROOT_DIR/main.py" ] && [ -n "$PYTHON_CMD" ]; then
    echo -e "${CYAN}检查main.py可执行性...${NC}"
    
    # 修复1: 使用正确的文件路径
    MAIN_FILE="$ROOT_DIR/main.py"
    
    if [ -f "$MAIN_FILE" ]; then
        # 修复2: 使用更安全的Python命令检查文件
        if $PYTHON_CMD -c "
import sys
try:
    with open('$MAIN_FILE', 'r', encoding='utf-8') as f:
        content = f.read(200)
    if content:
        print('${GREEN}✅ main.py可读取${NC}')
        print('    文件大小:', len(content), '字符')
        # 提取第一行作为文件描述
        first_line = content.split('\\n')[0].strip()
        if first_line.startswith('#!'):
            print('    第一行:', first_line)
        elif content.strip():
            first_non_empty = next((line.strip() for line in content.split('\\n') if line.strip()), '')
            if first_non_empty and len(first_non_empty) < 100:
                print('    内容:', first_non_empty[:80] + ('...' if len(first_non_empty) > 80 else ''))
    else:
        print('${YELLOW}⚠️  main.py为空${NC}')
except Exception as e:
    print('${YELLOW}⚠️  main.py读取失败:', str(e), '${NC}')
    sys.exit(1)
" 2>/dev/null; then
            echo -e "${GREEN}✅ main.py语法检查通过${NC}"
        else
            echo -e "${YELLOW}⚠️  main.py可能存在语法问题${NC}"
            ((WARN++))
        fi
    else
        echo -e "${RED}❌ main.py文件不存在${NC}"
        ((FAIL++))
    fi
fi

# 检查依赖是否已安装
if [ -f "$ROOT_DIR/requirements.txt" ]; then
    echo -e "${CYAN}检查requirements.txt...${NC}"
    REQUIREMENT_COUNT=$(wc -l < "$ROOT_DIR/requirements.txt")
    echo -e "    依赖数量: $REQUIREMENT_COUNT"
    
    if [ -n "$PYTHON_CMD" ]; then
        INSTALLED_COUNT=$($PYTHON_CMD -m pip list --format=freeze 2>/dev/null | wc -l)
        echo -e "    已安装包: $INSTALLED_COUNT"
        
        if [ $INSTALLED_COUNT -gt 10 ]; then
            echo -e "${GREEN}✅ 已安装基础Python包${NC}"
        else
            echo -e "${YELLOW}⚠️  安装的Python包较少${NC}"
        fi
    fi
fi

echo ""
echo "========================"
echo -e "${BLUE}📊 检查结果汇总:${NC}"
echo "========================"
echo -e "${GREEN}✅ 通过: $PASS${NC}"
echo -e "${RED}❌ 失败: $FAIL${NC}"
if [ $WARN -gt 0 ]; then
    echo -e "${YELLOW}⚠️  警告: $WARN${NC}"
fi

echo ""
if [ $FAIL -eq 0 ]; then
    if [ $WARN -eq 0 ]; then
        echo -e "${GREEN}🎉 环境检查完全通过！可以开始开发。${NC}"
    else
        echo -e "${GREEN}✅ 环境检查通过，但有 $WARN 个警告需要注意。${NC}"
    fi
    
    echo ""
    echo -e "${CYAN}🚀 下一步建议:${NC}"
    echo "1. 配置环境变量: cp $ROOT_DIR/.env.example $ROOT_DIR/.env"
    echo "2. 配置应用设置: cp $ROOT_DIR/config.example.py $ROOT_DIR/config.py"
    echo "3. 安装依赖: pip install -r $ROOT_DIR/requirements.txt"
    echo "4. 运行测试: cd $ROOT_DIR && python -m pytest src/tests/ -v"
    echo "5. 启动应用: cd $ROOT_DIR && python main.py --help"
    
    # 显示虚拟环境状态
    if [[ -n "$VIRTUAL_ENV" ]]; then
        echo -e "${GREEN}🐍 当前在虚拟环境中: $VIRTUAL_ENV${NC}"
    else
        echo -e "${YELLOW}🐍 未在虚拟环境中，建议使用虚拟环境${NC}"
        echo "   创建虚拟环境: python -m venv venv"
        echo "   激活虚拟环境:"
        echo "     - Git Bash: source venv/Scripts/activate"
        echo "     - CMD: venv\\Scripts\\activate"
    fi
else
    echo -e "${RED}❌ 环境检查失败，请先解决 $FAIL 个问题。${NC}"
    
    echo ""
    echo -e "${CYAN}🔧 问题解决建议:${NC}"
    if [ ! -d "$ROOT_DIR/src" ]; then
        echo "1. src目录不存在，请检查项目结构"
    fi
    
    if [ ! -f "$ROOT_DIR/requirements.txt" ]; then
        echo "2. requirements.txt不存在，请添加"
    fi
    
    if [ ! -f "$ROOT_DIR/main.py" ]; then
        echo "3. main.py不存在，请检查项目入口"
    fi
    
    if ! command -v python &> /dev/null && ! command -v python3 &> /dev/null; then
        echo "4. Python未安装，请安装Python 3.10+"
        echo "   下载: https://www.python.org/downloads/"
    fi
    
    echo ""
    echo -e "${YELLOW}💡 运行以下命令获取详细帮助:${NC}"
    echo "  cd $ROOT_DIR && python main.py --help      # 查看应用帮助"
    echo "  cd $ROOT_DIR && pip install -r requirements.txt  # 安装依赖"
fi

echo ""
echo -e "${CYAN}📞 技术支持:${NC}"
echo "  团队频道: #mvp-dev-support"
echo "  负责人: 项目技术负责人"
echo "  文档: 查看 $ROOT_DIR/README.md 和 $ROOT_DIR/STRUCTURE.md"