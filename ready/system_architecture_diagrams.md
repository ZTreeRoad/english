# 英语学习助手系统架构与流程图

## 系统架构图

```mermaid
graph TB
    subgraph "English Learning Assistant System"
        subgraph "Frontend Layer"
            A["index.html<br/>用户界面"]
        end
        
        subgraph "Backend Layer"
            B["Flask/FastAPI<br/>Web服务器"]
            C["核心业务模块"]
            D["词汇管理器<br/>VocabularyManager"]
        end
        
        subgraph "Data Layer"
            E["COCA20000.json<br/>词库数据"]
            F["vocabulary.json<br/>用户生词本"]
        end
        
        subgraph "External Services"
            G["AI生成服务<br/>(可选)"]
        end
    end
    
    A -- "HTTP请求" --> B
    B -- "调用" --> C
    C -- "管理" --> D
    D -- "读取/写入" --> E
    D -- "读取/写入" --> F
    C -- "请求" --> G
    
    style A fill:#aaffaa
    style B fill:#aaaaff
    style C fill:#aaaaff
    style D fill:#aaaaff
    style E fill:#ffaaaa
    style F fill:#ffaaaa
    style G fill:#aafafa
```

## 系统流程图

### 1. 整体系统工作流程

```mermaid
flowchart TD
    Start([系统启动]) --> Init[初始化生词本]
    Init --> LoadVocab{检查生词本是否存在?}
    LoadVocab -->|否| LoadCoca[从COCA20000.json加载高频词<br/>设置初始熟练度为D]
    LoadVocab -->|是| LoadExist[从文件加载现有生词本]
    LoadCoca --> Schedule[设置定时任务]
    LoadExist --> Schedule
    Schedule --> Server[启动Web服务器<br/>监听端口8000]
    Server --> Wait[等待用户请求]
    Wait --> Req{用户请求类型}
    
    Req -->|获取文章| GenArt[生成包含生词的文章]
    Req -->|单词点击| Click[记录单词点击并更新熟练度]
    Req -->|生成新文章| NewArt[生成新文章]
    
    GenArt --> ShowArt[返回文章及生词信息]
    ShowArt --> Wait
    Click --> Update[更新数据库并保存]
    Update --> Wait
    NewArt --> ShowNew[返回新文章及生词信息]
    ShowNew --> Wait
    
    Schedule --> Cleanup[定期清理未使用单词]
    Schedule --> Refill[补充生词本到目标大小]
    Cleanup --> Wait
    Refill --> Wait
```

### 2. 获取文章流程

```mermaid
flowchart LR
    A[用户请求获取文章] --> B[调用generate_article_with_vocabulary()]
    B --> C[从生词本中随机选择10个单词]
    C --> D[使用AI模型基于生词生成文章]
    D --> E[确保生词出现在文章中]
    E --> F[构建返回数据结构]
    F --> G[返回文章、生词详情和统计信息]
    G --> H[前端展示文章]
```

### 3. 单词学习与熟练度更新流程

```mermaid
flowchart TD
    A[用户点击文章中的生词] --> B[前端发送单词点击请求到后端]
    B --> C[后端接收word参数]
    C --> D{单词在生词本中?}
    D -->|否| E[返回错误状态]
    D -->|是| F[调用handle_word_click更新单词]
    F --> G[增加click_count]
    G --> H[提升熟练度等级]
    H --> I[更新last_clicked时间]
    I --> J[保存生词本到文件]
    J --> K[返回成功状态]
    E --> L[前端显示错误信息]
    K --> M[前端更新UI]
```

### 4. 定时维护任务流程

```mermaid
flowchart TD
    A[定时任务触发] --> B{执行清理还是补充?}
    B -->|清理| C[运行cleanup_task]
    B -->|补充| D[运行refill_vocabulary]
    
    C --> E[遍历生词本中所有单词]
    E --> F{单词连续3次未被点击?}
    F -->|是| G[从生词本中移除单词]
    F -->|否| H[保留单词]
    G --> I[保存更新后的生词本]
    H --> I
    I --> J[结束清理任务]
    
    D --> K{生词本数量<VOCABULARY_SIZE?}
    K -->|是| L[从COCA20000.json按频率补充缺失单词]
    K -->|否| M[无需补充]
    L --> N[新单词熟练度设为D]
    N --> O[保存更新后的生词本]
    M --> P[结束补充任务]
    O --> P
    J --> A
    P --> A
```

## 组件说明

1. **前端层**：
   - [index.html](file:///home/seu/english/index.html)：用户界面，负责展示文章和生词，并处理用户交互
   - 提供生词悬停提示功能
   - 实现了文章刷新和统计数据展示

2. **后端层**：
   - 基于Flask或FastAPI的Web服务器
   - 实现了三个主要API接口：获取文章、记录单词点击、生成新文章
   - 包含异常处理和数据验证机制

3. **数据管理层**：
   - VocabularyManager：管理用户的生词本
   - Word类：表示单个单词及其属性（翻译、音标、熟练度等）
   - 实现了生词本的加载、保存和维护

4. **数据存储层**：
   - COCA20000.json：提供高质量的英文词库
   - 用户生词本文件：持久化存储用户的个性化学习数据

5. **AI辅助层**：
   - 可选的AI生成服务，用于根据选定的生词生成有意义的短文

这个系统的核心思想是通过在上下文中学习单词来提高记忆效率，同时利用间隔重复原理来优化学习效果。系统会根据用户的互动情况动态调整单词的熟练度，并定期清理不常用的单词，补充新的单词，以保持生词本的有效性。