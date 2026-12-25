# 工程结构：lake、文件与命名

<p class="lede">前面讲的都是一段代码怎么写。这一章讲一个工程怎么放：文件怎么分、依赖怎么连、命令怎么跑。</p>

## 一个 Lean 工程的最小形状

```
sqrt2-irrational/
├── lakefile.toml
├── lean-toolchain
└── IrrationalTwo/
    ├── Basic.lean
    ├── Parity.lean
    ├── SqrtTwo.lean
    └── Tutorial.lean
```

- `lakefile.toml` 声明工程名、版本与依赖。本项目没有 `require mathlib`，==唯一依赖就是 Lean 内核==。
- `lean-toolchain` 只写一行，锁定编译器版本，例如 `leanprover/lean4:v4.7.0`。换机器时版本不会漂。
- `IrrationalTwo/` 是源码目录，目录名同时充当命名空间的一部分。

## 四个文件的分工

| 文件 | 内容 | 依赖 |
|---|---|---|
| `Basic.lean` | `Even`、`Odd` 的定义与最基础引理 | 无 |
| `Parity.lean` | 非奇即偶、奇偶互斥、平方保持奇偶 | `Basic` |
| `SqrtTwo.lean` | 关键引理、无限递降、主定理 | `Parity` |
| `Tutorial.lean` | 教程里出现的每个小例子 | 以上全部 |

- 依赖是一条直线：`Basic → Parity → SqrtTwo`。==没有循环 import，Lean 也不允许==。
- 这样分的好处是改一处只重编下游：改 `Basic` 要全编，改 `Tutorial` 只编它自己。

## import 与命名空间

每个文件开头两行：

```lean
import IrrationalTwo.Basic

namespace IrrationalTwo
```

- `import` 带完整路径，用点分隔，不带 `.lean` 后缀。
- `namespace` 让名字自动加前缀：文件里写 `even_or_odd`，外部看到的是 `IrrationalTwo.even_or_odd`。
- 同一命名空间下引用自家引理不用写前缀；跨文件引用要看是否 `open` 了该命名空间。

::: note 文件与命名空间可以不同名
目录 `IrrationalTwo/` 加文件名 `Basic.lean`，模块名是 `IrrationalTwo.Basic`，而 `namespace` 里写什么由人决定。本项目让两者一致，==因为不一致时读代码的负担全落在人身上==。
:::

## 三个命令

```bash
lake build              # 编译整个工程
lake env lean file.lean # 单独检查一个文件
lake clean              # 清掉构建产物
```

- `lake build` 是最终验证：==它跑完没有报错，才谈得上「证明通过」==。
- 改一行代码后重跑，Lake 只重编受影响的部分；第一次编译慢，之后是秒级。
- 在编辑器里保存文件时会自动检查，但那只影响显示，==结论仍以 `lake build` 为准==。

## 命名约定

- 命题用陈述式：`even_or_odd`、`no_square_is_twice_square`，读名字就知道在说什么。
- ==不要用 `lemma1`、`aux` 这种名字==——两个月后自己也要靠名字回忆。
- 假设名短、引理名长：假设是临时的（`h`、`hk`、`hsq`），引理要被反复引用。

- 一条实用判断：如果一个引理的名字需要看代码才能懂，这个名字就该改。
