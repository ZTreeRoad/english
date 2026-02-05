# 后端服务伪代码

## 1. 项目初始化与依赖

```
导入必要的库
- Flask/FastAPI (web框架)
- json (JSON处理)
- random (随机数)
- openai或其他AI生成库 (可选)
- os, sys等标准库

定义全局变量
- VOCABULARY_SIZE = 100 (生词本大小)
- ARTICLE_WORDS_COUNT = 10 (文章中生词数量)
- ARTICLE_LENGTH = 100 (文章总长度)
- WORD_UNSEEN_THRESHOLD = 3 (未点击次数阈值)
- COCA_JSON_PATH = 'COCA20000.json' (词库路径)
```

## 2. 数据结构定义

```
定义Word类
- 属性:
  - word: 单词
  - translation: 中文翻译
  - phonetic: 音标
  - proficiency: 熟练度 (A/B/C/D)
  - click_count: 点击次数
  - last_clicked: 最后点击时间
  - added_date: 添加日期

定义VocabularyManager类
- 属性:
  - words: 生词本字典 {word: Word对象}
  - coca_words: COCA词库
- 方法:
  - load_coca_words(): 从COCA20000.json加载词库
  - load_vocabulary(): 从本地文件加载生词本
  - save_vocabulary(): 保存生词本到文件
  - add_word(word): 添加单词到生词本
  - remove_word(word): 从生词本移除单词
  - update_proficiency(word, clicked): 根据点击情况更新熟练度
  - get_random_words(count): 获取指定数量的随机单词
  - fill_to_size(target_size): 补充生词本到目标大小
  - cleanup_unseen_words(): 清理长时间未点击的单词
```

## 3. 核心业务逻辑

### 3.1 初始化生词本
```
函数 initialize_vocabulary():
  如果生词本不存在或为空:
    从COCA20000.json加载前VOCABULARY_SIZE个高频词到生词本
    所有单词初始熟练度设为D
  否则:
    从文件加载现有生词本
```

### 3.2 AI生成短文
```
函数 generate_article_with_vocabulary():
  从生词本中随机选取ARTICLE_WORDS_COUNT个单词
  使用AI模型或算法基于这些单词生成约ARTICLE_LENGTH词的短文
  确保选中的生词出现在短文中
  返回包含生词的文章文本和生词详细信息
```

### 3.3 处理单词点击
```
函数 handle_word_click(word):
  更新单词的点击计数
  调整熟练度等级(A->B->C->D)
  记录最后点击时间
  保存更新后的生词本
```

## 4. API接口实现

### 4.1 获取文章接口
```
@app.route('/api/article')
函数 get_article():
  article_data = generate_article_with_vocabulary()
  
  返回JSON格式:
  {
    "article": 生成的文章文本,
    "vocabularyWords": {
      "word1": {"translation": "...", "phonetic": "..."},
      "word2": {"translation": "...", "phonetic": "..."}
    },
    "stats": {
      "vocabularyCount": 生词本中单词总数,
      "avgProficiency": 平均熟练度
    }
  }
```

### 4.2 单词点击接口
```
@app.route('/api/word-clicked', methods=['POST'])
函数 record_word_click():
  从请求体获取单词
  word = request.json.get('word')
  
  如果单词存在于生词本:
    调用handle_word_click更新熟练度
    返回成功状态
  
  返回JSON: {"status": "success"|"error", "message": "..." }
```

### 4.3 生成新文章接口
```
@app.route('/api/generate-article', methods=['POST'])
函数 generate_new_article():
  调用generate_article_with_vocabulary()
  返回与get_article相同的JSON格式
```

## 5. 定时任务

### 5.1 清理未使用的单词
```
函数 cleanup_task():
  遍历生词本中的所有单词
  对于每个单词:
    如果最近WORD_UNSEEN_THRESHOLD次文章中都没有被点击:
      从生词本中移除
  保存更新后的生词本
```

### 5.2 补充生词本
```
函数 refill_vocabulary():
  如果生词本中的单词数量小于VOCABULARY_SIZE:
    从COCA20000.json中按词频顺序补充缺失的单词
    新增单词的熟练度设为D
  保存更新后的生词本
```

## 6. 主程序流程

```
主函数 main():
  初始化词汇管理器
  调用initialize_vocabulary()
  
  设置定时任务清理和补充生词本
  
  启动Web服务器
  监听端口8000
  注册API路由
  开始接受请求
```

## 7. 异常处理

```
对每个API接口添加异常处理:
- 捕获可能的错误
- 记录错误日志
- 返回适当的错误响应

数据验证:
- 验证请求参数的有效性
- 检查单词是否存在
- 验证数据完整性
```