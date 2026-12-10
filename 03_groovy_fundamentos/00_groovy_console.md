# The Groovy Console

The very first thing we need for any kind of development is a fast feedback loop that validates and verifies that our code behaves as expected. Otherwise, our code is just literature.

Our ultimate target is **Jenkins**. While Jenkins includes a built-in Script Console (`Manage Jenkins -> Script Console`) for validating scripts, having a lightweight local environment—a sandbox where we can experiment without touching a Jenkins controller—makes learning and testing much faster.

Apache Groovy provides a desktop GUI tool called the **Groovy Console** (built on Java Swing), which you can install locally from the [official Groovy download page](https://groovy-lang.org/download.html).

- Validate and verify Groovy code quickly
- Prepare scripts for Jenkins automation
- Experiment safely in an isolated sandbox

> **Jenkins Version Note:** Modern Jenkins controllers run on Java 17 or 21, while Jenkins Pipeline's CPS engine still executes a Groovy 2.4-compatible subset. For general Groovy learning, **Groovy 4.0 (LTS)** on JDK 21 is recommended.

---

## Running Groovy via Docker

As an alternative to a local installation, you can use the [official Groovy Docker image](https://hub.docker.com/_/groovy):

```bash
# Start an interactive Groovy shell (groovysh)
docker run -it --rm groovy:4.0-jdk21

# Run a local Groovy script inside the container
docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy <script.groovy> [script-args]

# Start an interactive console and bound local folder
docker run -it --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 sh
```

> Reference: https://groovy-lang.gitlab.io/101-scripts/docker/basico-en.html

### 1. Create a Test Script

Create a file named `BasicDocker.groovy` in your working directory:

```groovy
println "------------------------------------------------------------------"
println "Hello"
System.getenv().each {
    println it
}
println "------------------------------------------------------------------"

```

### 2. Execute the Script

From the directory containing `BasicDocker.groovy`, run:

```bash
docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy BasicDocker.groovy

```

* `-v "$PWD":/home/groovy/scripts`: Mounts your current host directory into the container (quoted to handle spaces in folder paths).
* `-w /home/groovy/scripts`: Sets the working directory inside the container.
* `groovy:4.0-jdk21`: Pins Groovy 4.0 on JDK 21 for reproducible runs (you can also use `groovy:5.0-jdk21` to test Groovy 5 features).

---

## Demo: Assertions and Debugging

Create `playground/00_groovy_console.groovy`:

```groovy
def x = 5

x += 5

println x
assert x == 10

```

Navigate into `playground` and run it:

```bash
docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 00_groovy_console.groovy

```

**Output:**

```text
10

```

### Testing Failing Assertions

Update the assertion so that it fails:

```diff
 def x = 5
 
 x += 5
 
 println x
-assert x == 10
+assert x == 11

```

You can also attach a custom failure message using a colon (`:`):

```diff
 def x = 5
 
 x += 5
 
 println x
-assert x == 11
+assert x == 11 : "Value was not eleven"

```

Running the script again produces Groovy's detailed **Power Assertion** output, showing the exact values of every sub-expression:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 00_groovy_console.groovy
10
Caught: java.lang.AssertionError: Value was not eleven. Expression: (x == 11). Values: x = 10
java.lang.AssertionError: Value was not eleven. Expression: (x == 11). Values: x = 10
	at 00_groovy_console.run(00_groovy_console.groovy:6)

```
