import pandas as pd

# 读取 Excel 文件（改为你的文件名）
df = pd.read_excel('COCA20000.xlsx')

# 转为字典列表
data = df.to_dict(orient='records')

# 保存为 JSON（确保支持中文和音标）
import json
with open('COCA20000.json', 'w', encoding='utf-8') as f:
    json.dump(data, f, ensure_ascii=False, indent=2)

print("✅ 转换完成！已生成 words.json")

