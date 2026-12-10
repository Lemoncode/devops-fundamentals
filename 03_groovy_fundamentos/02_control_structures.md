# Control Structures

To do anything meaningful in our scripts, we need **control structures**, ways for the code to make decisions and repeat actions based on the values it holds.

### Conditionals (`if / else`)

The most essential control structure in Groovy is the `if / else` block, which looks just like Java or C#:

```groovy
if (isProgrammer) {
    println "He's a programmer, alright"
} else {
    println "Not a programmer, though"
}

```

### Standard `for` and `while` Loops

Classic `for` and `while` loops also follow standard C-style syntax:

```groovy
for (int i = 0; i < courseCount; i++) {
    println "Chris made course " + (i + 1) + "!!!"
}

```

```groovy
int i = 0

while (i < courseCount) {
    println "Chris made course " + (i + 1) + "!!!"
    i++
}

```

### `for-each` / `for-in` Loops

One loop that looks similar to Java—but differs from C#'s `foreach`—is Groovy's `for-each` (or `for-in`) loop. You declare an iterator variable and the array or collection to iterate over, separated by either a colon (`:`) or the `in` keyword:

```groovy
String[] singers = ["Bob", "George", "Jeff", "Roy", "Tom"]

for (String singer : singers) {
    println singer
}

// Idiomatic Groovy alternative using 'in'
for (singer in singers) {
    println singer
}

```

### Idiomatic Iteration with `.each`

In Groovy, you can replace boilerplate loops with the `.each` method, which passes each element into a **closure** (or a Java-style lambda in Groovy 3.0+):

```groovy
// Closure with an explicit parameter
singers.each { x -> println x }

// Java-style lambda syntax (Groovy 3.0+ only)
singers.each(x -> println(x))

```

When a closure takes only a single parameter, you can omit the parameter declaration and use Groovy's implicit `it` variable inside curly braces `{}`:

```groovy
singers.each { println it }

```

> **Jenkins Pipeline Tip:** Stick to Groovy closure syntax (`singers.each { x -> println x }` or `singers.each { println it }`) rather than Java arrow lambdas (`x -> ...`). Jenkins Pipeline's CPS engine runs on a Groovy 2.4-compatible parser and will reject `->` lambdas. Also note that in Jenkins Pipelines, standard `for (singer in singers)` loops are safer than `.each` when calling pipeline steps like `sh` or `echo`.

---

## Demo: Control Structures

Create `playground/02_control_structures.groovy`:

```groovy
int courseCount = 14
Boolean isProgrammer = true
String[] singers = ["Bob", "George", "Jeff", "Roy", "Tom"]

if (isProgrammer) {
    println "He's a programmer"
} else {
    println "Not a programmer"
}

for (int i = 0; i < courseCount; i++) {
    println "Chris made course " + (i + 1) + "!!!"
}

for (String singer : singers) {
    println singer
}

singers.each { x -> println x }
singers.each { println it }

```

Execute the script with Docker:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 02_control_structures.groovy
He's a programmer
Chris made course 1!!!
Chris made course 2!!!
Chris made course 3!!!
Chris made course 4!!!
Chris made course 5!!!
Chris made course 6!!!
Chris made course 7!!!
Chris made course 8!!!
Chris made course 9!!!
Chris made course 10!!!
Chris made course 11!!!
Chris made course 12!!!
Chris made course 13!!!
Chris made course 14!!!
Bob
George
Jeff
Roy
Tom
Bob
George
Jeff
Roy
Tom

```