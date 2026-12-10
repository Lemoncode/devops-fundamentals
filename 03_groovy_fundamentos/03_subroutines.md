# Subroutines

You won't get very far with any scripting task before wanting to organize your code into **subroutines**—named blocks of logic you can reuse and reason about cleanly.

In day-to-day scripting, it helps to think of subroutines in two categories based on what they do:
- **Value-returning functions:** Compute and return a result (with an explicit return type like `String`, or `def`).
- **Void methods (procedures):** Perform an action or side effect—such as printing to the console—without returning a value, declared using the `void` keyword (just like in Java and C#).

> **Under the Hood:** Because Groovy compiles scripts into a class extending `groovy.lang.Script`, every subroutine you define in a script is technically a method on that script class.

Suppose in our CI/CD builds we need to generate user credentials from people's names:
1. A **value-returning subroutine** (`getUserName`) that takes a first and last name and returns a username (`first initial + last name` in lowercase, skipping duplicate-name handling for now).
2. A **`void` subroutine** (`printCredentials`) that formats and outputs the generated username to the console.

---

## Demo: Subroutines

Create `playground/03_subroutines.groovy` and start with a test assertion before implementing the function:

```groovy
assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"

```

Now implement `getUserName` above the assertion:

```diff
+String getUserName(String firstName, String lastName) {
+    return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
+}
+
 assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"

```

> **Groovy Idiom Note:** In Groovy, the `return` keyword on the final line of a method is optional, and you can also access the first character with `firstName[0]`. Explicit `return` and `.substring(0, 1)` are great for readability—especially for developers coming from Java.

Run the script using Docker:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 03_subroutines.groovy

```

When the assertion passes, the CLI outputs nothing and exits cleanly with status `0` (if you run the same code in the GUI **Groovy Console**, its output pane will display `Result: null`).

### Printing the Return Value

Let's print the returned username to verify the output visually:

```diff
 String getUserName(String firstName, String lastName) {
     return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
 }
 
 assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"
+
+println(getUserName("Jaime", "Salas"))

```

### Adding a `void` Subroutine

Next, add `printCredentials` using the `void` return type and Groovy string interpolation (`${cred}`):

```diff
 String getUserName(String firstName, String lastName) {
     return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
 }
 
 assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"
 
 println(getUserName("Jaime", "Salas"))
+
+void printCredentials(cred) {
+    println("UserName is ${cred}")
+}
+
+printCredentials(getUserName("Jaime", "Salas"))

```

Run the script:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 03_subroutines.groovy
jsalas
UserName is jsalas

```

### Processing Arrays of Names

Finally, update the script to iterate through parallel arrays of first and last names:

```diff
 String getUserName(String firstName, String lastName) {
     return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
 }
 
 assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"
 
-println(getUserName("Jaime", "Salas"))
-
 void printCredentials(cred) {
     println("UserName is ${cred}")
 }
 
-printCredentials(getUserName("Jaime", "Salas"))
+String[] firstNames = ["Ferra", "Dani", "Jordi", "Joan", "Martin"]
+String[] lastNames = ["Adriá", "García", "Cruz", "Roca", "Berasategi"]
+
+for (int i = 0; i < firstNames.size(); i++) {
+    printCredentials(
+        getUserName(firstNames[i], lastNames[i])
+    )
+}

```

Execute the final version:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 03_subroutines.groovy
UserName is fadriá
UserName is dgarcía
UserName is jcruz
UserName is jroca
UserName is mberasategi
```
