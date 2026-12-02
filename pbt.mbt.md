# Property Based Testing for MoonBit

## 描述规律的测试

假设我们实现了一个数组反转函数 `reverse`，并为 `[]`、`[1]` 和 `[1, 2, 3]` 分别写了单元测试。所有测试都通过了，并且 Coverage 报告也说这已经覆盖了全部分支，但这究竟给了你多少信心？它只能说明程序正确处理了我们想到的几个输入，但不能推出对于所有可能的数组，这个实现都正确。

模糊测试 (fuzzing) 是一种常见的测试方案，它会通过生成大量的随机数据输入到一个程序中，并监视程序异常。在我们这个例子中，其实并不容易运用 fuzzing 来分析 `reverse` 的正确性。假设我们的真的有一个源可以生成大量的随机数据 `xs: Array[Int]`，我们通过调用函数 `ys = reverse(xs)` 得到一个结果 `ys` ，当我们并不知道 `ys` 的正确性，除非我们有个已经实现正确的 oracle `reverse_` 可以进行差分（当然差分也是一种重要思路，我们后续会进一步讨论它）。

这正是传统测试思路的局限所在：我们总试图去断言某一个特定输入到底对应哪一个确切的输出值（$f(x) \stackrel{?}{=} y$）。一旦离开了硬编码的期望值或现成的参考实现，测试便寸步难行。破局的关键在于**转变提问的方式**：与其寻找另一个 `reverse_` 来对比单次运行的输出，不如考虑：不论具体数据如何，这个操作在代数上必须满足哪些恒等关系？稍加思索我们不难得到如下关系：

1. **保长性**：$\operatorname{len}(\operatorname{reverse}(xs)) = \operatorname{len}(xs)$
2. **首尾互换**：若数组非空，则 $\operatorname{head}(\operatorname{reverse}(xs)) = \operatorname{last}(xs)$
3. **对合性**：$\operatorname{reverse}(\operatorname{reverse}(xs)) = xs$
4. **反分配律**：$\forall xs, ys,\operatorname{reverse}(xs \mathbin{+} ys) = \operatorname{reverse}(ys) \mathbin{+} \operatorname{reverse}(xs)$


这些独立于具体取值、描述系统全局规律的命题，就是 **Property**。Property-based testing 的本质，就是将这些命题变成自动化的证伪机器。

