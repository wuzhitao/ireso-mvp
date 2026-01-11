#!/bin/bash
# Git Bash专用极简工作流

# 颜色定义（Git Bash兼容）
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
CYAN='\033[0;36m'
NC='\033[0m' # No Color

# 彩色输出函数
print_info() { echo -e "${CYAN}ℹ️  $1${NC}"; }
print_success() { echo -e "${GREEN}✅ $1${NC}"; }
print_warning() { echo -e "${YELLOW}⚠️  $1${NC}"; }
print_error() { echo -e "${RED}❌ $1${NC}"; }

# 帮助信息
show_help() {
    echo -e "${CYAN}Git Bash极简工作流${NC}"
    echo "专为2-3人小团队设计"
    echo ""
    echo "使用方法: ./git-workflow.sh <命令> [参数]"
    echo ""
    echo -e "${YELLOW}核心命令:${NC}"
    echo -e "  ${GREEN}start <任务名>${NC}    - 开始新功能"
    echo -e "  ${GREEN}finish${NC}           - 完成任务"
    echo -e "  ${GREEN}update${NC}           - 更新代码"
    echo -e "  ${GREEN}status${NC}           - 查看状态"
    echo -e "  ${GREEN}switch <分支>${NC}    - 切换分支"
    echo ""
    echo -e "${YELLOW}示例:${NC}"
    echo "  ./git-workflow.sh start fix-bug"
    echo "  ./git-workflow.sh finish"
    echo ""
    echo -e "${CYAN}快捷命令（配置后可用）:${NC}"
    echo "  ireso-start <任务名>    # 同 ./git-workflow.sh start"
    echo "  ireso-finish           # 同 ./git-workflow.sh finish"
}

# 检查Git仓库
check_git_repo() {
    if [ ! -d ".git" ]; then
        print_error "当前目录不是Git仓库"
        exit 1
    fi
}

# 开始新功能
start_feature() {
    check_git_repo
    
    if [ -z "$1" ]; then
        print_error "请提供任务名称"
        echo "示例: ./git-workflow.sh start fix-forecast-bug"
        exit 1
    fi
    
    local task_name="$1"
    local branch_name="feature/$task_name"
    
    print_info "开始新任务: $task_name"
    
    # 切换到develop分支
    print_info "同步develop分支..."
    git checkout develop 2>/dev/null || {
        print_warning "develop分支不存在，从main创建..."
        git checkout main
        git checkout -b develop
    }
    
    # 拉取最新代码
    git pull origin develop 2>/dev/null || echo "首次推送需要设置远程仓库"
    
    # 创建功能分支
    print_info "创建分支: $branch_name"
    git checkout -b "$branch_name"
    
    print_success "✅ 新分支创建完成: $branch_name"
    print_info "💡 开始开发吧！完成后运行: ./git-workflow.sh finish"
}

# 完成任务
finish_feature() {
    check_git_repo
    
    local current_branch=$(git branch --show-current)
    
    # 检查是否在功能分支
    if [[ "$current_branch" == "main" || "$current_branch" == "develop" ]]; then
        print_error "当前在 $current_branch 分支"
        print_info "请在功能分支上运行此命令"
        exit 1
    fi
    
    print_info "完成任务: $current_branch"
    
    # 检查是否有未提交的更改
    if ! git diff --quiet || ! git diff --cached --quiet; then
        print_info "发现未提交的更改"
        git status --short
        
        read -p "是否提交更改？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            read -p "提交消息: " commit_msg
            git add .
            git commit -m "$commit_msg [phase:1]"
            print_success "更改已提交"
        else
            print_warning "未提交更改，继续合并..."
        fi
    fi
    
    # 切换到develop分支
    print_info "切换到develop分支..."
    git checkout develop
    git pull origin develop 2>/dev/null || echo "注意：首次需要设置远程仓库"
    
    # 合并功能分支
    print_info "合并分支 $current_branch..."
    git merge --no-ff "$current_branch" -m "Merge $current_branch [phase:1]"
    
    # 推送到远程
    print_info "推送到远程仓库..."
    git push origin develop 2>/dev/null || echo "注意：首次需要设置远程仓库"
    
    # 删除本地分支
    print_info "删除本地分支..."
    git branch -d "$current_branch"
    
    print_success "✅ 任务完成！分支 $current_branch 已合并到develop"
}

# 更新本地代码
update_local() {
    check_git_repo
    
    print_info "更新本地代码库..."
    
    # 获取远程更新
    git fetch origin 2>/dev/null || {
        print_warning "远程仓库未设置，跳过fetch"
    }
    
    # 更新develop分支
    print_info "更新develop分支..."
    git checkout develop
    git pull origin develop 2>/dev/null || echo "注意：首次需要设置远程仓库"
    
    # 如果当前在其他分支，尝试更新
    local current_branch=$(git branch --show-current)
    if [[ "$current_branch" != "develop" ]]; then
        print_info "当前在分支: $current_branch"
        read -p "是否更新此分支？(y/n): " -n 1 -r
        echo
        if [[ $REPLY =~ ^[Yy]$ ]]; then
            git checkout "$current_branch"
            git rebase develop || {
                print_error "更新冲突，请手动解决"
                print_info "解决冲突后运行: git rebase --continue"
                return 1
            }
            print_success "✅ 分支 $current_branch 更新完成"
        fi
    else
        print_success "✅ 代码库更新完成"
    fi
}

# 查看状态
show_status() {
    check_git_repo
    
    echo -e "${CYAN}📊 Git状态报告${NC}"
    echo "========================"
    
    # 当前分支
    local current_branch=$(git branch --show-current)
    echo -e "${GREEN}当前分支: $current_branch${NC}"
    
    # 分支图（简化）
    echo ""
    echo -e "${YELLOW}分支图:${NC}"
    git log --oneline --graph --all --decorate -10 2>/dev/null || echo "暂无提交历史"
    
    # 未提交的更改
    echo ""
    echo -e "${YELLOW}工作区状态:${NC}"
    git status --short
    
    # 最近提交
    echo ""
    echo -e "${YELLOW}最近提交:${NC}"
    git log --oneline -5 2>/dev/null || echo "暂无提交"
}

# 切换分支
switch_branch() {
    check_git_repo
    
    if [ -z "$1" ]; then
        # 显示可用分支
        echo -e "${CYAN}可用分支:${NC}"
        git branch -a | grep -v HEAD
        echo ""
        read -p "输入分支名: " branch_name
    else
        branch_name="$1"
    fi
    
    # 检查分支是否存在
    if git show-ref --verify --quiet "refs/heads/$branch_name"; then
        git checkout "$branch_name"
        print_success "✅ 切换到分支: $branch_name"
    elif git show-ref --verify --quiet "refs/remotes/origin/$branch_name"; then
        # 远程分支存在，创建本地跟踪分支
        git checkout -b "$branch_name" "origin/$branch_name"
        print_success "✅ 创建并切换到分支: $branch_name"
    else
        print_error "分支不存在: $branch_name"
        return 1
    fi
}

# 主逻辑
case "$1" in
    "start")
        start_feature "$2"
        ;;
    "finish")
        finish_feature
        ;;
    "update")
        update_local
        ;;
    "status")
        show_status
        ;;
    "switch")
        switch_branch "$2"
        ;;
    "help"|"")
        show_help
        ;;
    *)
        print_error "未知命令: $1"
        show_help
        exit 1
        ;;
esac
