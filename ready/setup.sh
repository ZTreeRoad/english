#!/bin/bash

echo "🔧 正在为 english 项目配置虚拟环境..."

# 1. 创建虚拟环境
python3 -m venv venv || { echo "❌ 创建 venv 失败"; exit 1; }

# 2. 激活虚拟环境（这一步必须由 source 触发）
echo "✅ 虚拟环境创建完成，正在激活并安装依赖..."
source venv/bin/activate || { echo "❌ 激活失败"; exit 1; }

# 3. 升级 pip 并安装所需库
pip install --upgrade pip
pip install pandas openpyxl

# 4. 验证安装
python -c "import pandas as pd; print('🎉 成功！pandas 版本:', pd.__version__)" || { echo "❌ 安装失败"; exit 1; }

echo "✅ 安装全部完成！"
echo ""
echo "💡 下次进入项目时，只需运行："
echo "   source venv/bin/activate"
echo "   python your_script.py"
echo ""
echo "📌 退出环境用：deactivate"
