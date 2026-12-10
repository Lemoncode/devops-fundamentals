# Data Types

In our previous script, we worked with a number (`x = 5`) and performed arithmetic on it. **Groovy** is an **optionally typed** language, which gives you three ways to declare variables:

1. **Explicit typing:** Declare a specific Java/Groovy type (e.g., `int x = 5`).
2. **Type inference with `def`:** Let the Groovy runtime infer the type dynamically from the assigned value (e.g., `def x = 5`).
3. **Undeclared (Binding) variables:** Omit both the type and `def` (e.g., `x = 5`).

> **Best Practice Warning:** In Groovy scripts, omitting `def` or an explicit type (`x = 5`) places the variable into the global script `Binding` rather than local scope. Always prefer an explicit type or `def`—especially when writing Jenkins pipelines.

When learning a scripting language, four core data types cover roughly 90% of day-to-day scripting needs: **Strings**, **Integers**, **Floating-point/Decimal numbers**, and **Booleans**.

| Data Type | Groovy Keyword | Sample Data   |
|:---------:|:--------------:|---------------|
|  Strings  |     `String`   | `"Jaime Salas"` |
|  Integers |     `int`      | `0, 1, 2, 3`  |
|  Floats   |     `float`    | `0.5, 3.8`    |
|  Boolean  |     `boolean` / `Boolean` | `true, false` |

---

## Demo: Data Types

Create `playground/01_groovy_data_types.groovy`:

```groovy
String name = "Joe Doe"
int courseCount = 14
float salary = 999999.99
Boolean isProgrammer = true

println name + " has created " + courseCount + " courses." // [1]
println name + " is a programmer? " + isProgrammer // [1]
println name + " wishes his salary was " + salary // [1]

```

1. During string concatenation (`+`), Groovy automatically invokes `.toString()` on numbers and booleans.

Execute the script with Docker:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 01_groovy_data_types.groovy
Joe Doe has created 14 courses.
Joe Doe is a programmer? true
Joe Doe wishes his salary was 1000000.0

```

### Calling Methods on Primitives and Wrappers

Because everything in Groovy behaves like an object, we can chain methods directly—for example, capitalizing the boolean output:

```diff
 String name = "Joe Doe"
 int courseCount = 14
 float salary = 999999.99
 Boolean isProgrammer = true
 
 println name + " has created " + courseCount + " courses."
-println name + " is a programmer? " + isProgrammer
+println name + " is a programmer? " + isProgrammer.toString().capitalize()
 println name + " wishes his salary was " + salary

```

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 01_groovy_data_types.groovy
Joe Doe has created 14 courses.
Joe Doe is a programmer? True
Joe Doe wishes his salary was 1000000.0

```

### Precision Loss: `float` vs. `BigDecimal`

Notice that `999999.99` printed as `1000000.0`. Even if we format the output using `String.format()` (a static method on Java's `String` class), the extra penny remains:

```diff
 String name = "Joe Doe"
 int courseCount = 14
 float salary = 999999.99
 Boolean isProgrammer = true
 
 println name + " has created " + courseCount + " courses."
 println name + " is a programmer? " + isProgrammer.toString().capitalize()
-println name + " wishes his salary was " + salary
+println name + " wishes his salary was \$" + String.format("%.2f", salary)

```

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 01_groovy_data_types.groovy
Joe Doe has created 14 courses.
Joe Doe is a programmer? True
Joe Doe wishes his salary was $1000000.00

```

This happens because a 32-bit `float` only has ~7 significant digits of precision, so `999999.99` rounds to `1000000.0` in memory before printing. For exact decimal or currency values, use `BigDecimal` (which is also Groovy's default type when you declare a decimal with `def`):

```diff
 String name = "Joe Doe"
 int courseCount = 14
-float salary = 999999.99
+BigDecimal salary = 999999.99
 Boolean isProgrammer = true
 
 println name + " has created " + courseCount + " courses."
 println name + " is a programmer? " + isProgrammer.toString().capitalize()
-println name + " wishes his salary was \$" + String.format("%.2f", salary)
+println name + " wishes his salary was \$" + salary

```

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 01_groovy_data_types.groovy
Joe Doe has created 14 courses.
Joe Doe is a programmer? True
Joe Doe wishes his salary was $999999.99

```

> **Syntax Tip:** Unlike Java, Groovy does not require semicolons (`;`) at the end of statements—only use them if you put multiple statements on a single line.

### Summary: Choosing Between `def` and Explicit Types

* **Explicit types (`String`, `int`, `BigDecimal`)**: Best when precision matters or when documenting public methods and parameters.
* **`def` (Dynamic typing)**: Ideal for short scripts or when the right-hand side already makes the return type obvious (e.g., `def name = "Joe Doe"`).
* **Avoid untyped variables (`name = "Joe Doe"`)**: Keeps your scripts free of unintended global scope side effects.
