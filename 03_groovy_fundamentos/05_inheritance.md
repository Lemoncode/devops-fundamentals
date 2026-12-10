# Inheritance

Let's go one level deeper with encapsulation and cover **inheritance**. While you may not need full class hierarchies for simple Jenkins scripts, Groovy's object-oriented inheritance model tracks closely with Java and C#, making it a valuable tool to have in your toolbox—especially when building Jenkins Shared Libraries.

Groovy fully supports interfaces just like Java, though we'll skip them here since interfaces are primarily used to define contracts across systems you don't control. Instead, we'll focus on **class inheritance** and **abstract classes**, which come up far more often when sharing common logic in scripts.

An **abstract class** can contain working code and properties—unlike an interface, which only defines method signatures—but it **cannot be instantiated directly**. Think of it like the abstract concept of a "Car": nobody drives an abstract "Car," they drive concrete instances like a 2008 Pontiac or a Tesla Roadster. Both share common traits defined by the abstract concept, allowing you to put shared fields and methods in one place instead of duplicating code.

- Groovy supports both interfaces and class inheritance
- Abstract classes share properties and working methods across subclasses
- Abstract classes cannot be instantiated directly (`new User()` fails)
- Eliminates copy-and-paste duplication across related types

Let's expand our kitchen team scenario: we have **head chefs (`FirstChef`)** and **bakers (`Baker`)**. Every team member has a first name, a last name, and a generated username, so those belong in an `abstract class User`. On top of that, a `FirstChef` tracks a list of signature `dishes`, while a `Baker` has a `bake()` method.

---

## Demo: Inheritance

Create `playground/05_inheritance.groovy`, starting from our previous demo:

```groovy
class User {
    String firstName
    String lastName

    public String userName() {
        return buildUserName(this.firstName, this.lastName)
    }

    private String buildUserName(String firstName, String lastName) {
        return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
    }
}

User[] users = [
    new User(firstName: "Ferra", lastName: "Adria"),
    new User(firstName: "Dani", lastName: "Garcia"),
    new User(firstName: "Jordi", lastName: "Cruz"),
    new User(firstName: "Joan", lastName: "Roca"),
    new User(firstName: "Martin", lastName: "Berasategi"),
]

users.each { user -> println("UserName is ${user.userName()}") }

```

Run the baseline script:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 05_inheritance.groovy
UserName is fadria
UserName is dgarcia
UserName is jcruz
UserName is jroca
UserName is mberasategi

```

### 1. Mark `User` as `abstract`

Change `class User` to `abstract class User`:

```diff
-class User {
+abstract class User {
     String firstName
     String lastName
 
     public String userName() {
         return buildUserName(this.firstName, this.lastName)
     }
 
     private String buildUserName(String firstName, String lastName) {
         return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
     }
 }

```

Running the script now fails at compilation time—just as expected—because an `abstract` class cannot be instantiated directly (`You cannot create an instance from the abstract class 'User'`).

### 2. Create Subclasses Using `extends`

Define `FirstChef` and `Baker` as subclasses of `User` using the `extends` keyword:

```diff
 abstract class User {
     String firstName
     String lastName
 
     public String userName() {
         return buildUserName(this.firstName, this.lastName)
     }
 
     private String buildUserName(String firstName, String lastName) {
         return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
     }
 }
+
+class FirstChef extends User {
+    String[] dishes
+}
+
+class Baker extends User {
+    public void bake() {}
+}

```

Next, update the `users` array to instantiate concrete `FirstChef` objects instead of `User`:

```diff
 User[] users = [
-    new User(firstName: "Ferra", lastName: "Adria"),
-    new User(firstName: "Dani", lastName: "Garcia"),
-    new User(firstName: "Jordi", lastName: "Cruz"),
-    new User(firstName: "Joan", lastName: "Roca"),
-    new User(firstName: "Martin", lastName: "Berasategi"),
+    new FirstChef(firstName: "Ferra", lastName: "Adria"),
+    new FirstChef(firstName: "Dani", lastName: "Garcia"),
+    new FirstChef(firstName: "Jordi", lastName: "Cruz"),
+    new FirstChef(firstName: "Joan", lastName: "Roca"),
+    new FirstChef(firstName: "Martin", lastName: "Berasategi"),
 ]

```

### 3. Mixing Subtypes in a `User[]` Collection (Polymorphism)

Because both `FirstChef` and `Baker` inherit from `User`, we can store both types inside a single `User[]` array and inspect each instance at runtime using `instanceof`:

```diff
 abstract class User {
     String firstName
     String lastName
 
     public String userName() {
         return buildUserName(this.firstName, this.lastName)
     }
 
     private String buildUserName(String firstName, String lastName) {
         return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
     }
 }
 
 class FirstChef extends User {
     String[] dishes
 }
 
 class Baker extends User {
-    public void bake() {}
+    public void bake() {
+        println("Dessert ready")
+    }
 }
 
 User[] users = [
-    new FirstChef(firstName: "Ferra", lastName: "Adria"),
-    new FirstChef(firstName: "Dani", lastName: "Garcia"),
-    new FirstChef(firstName: "Jordi", lastName: "Cruz"),
-    new FirstChef(firstName: "Joan", lastName: "Roca"),
-    new FirstChef(firstName: "Martin", lastName: "Berasategi"),
+    new FirstChef(firstName: "Ferra", lastName: "Adria", dishes: ["Locura"]),
+    new FirstChef(firstName: "Dani", lastName: "Garcia", dishes: ["Mojama"]),
+    new FirstChef(firstName: "Jordi", lastName: "Cruz", dishes: ["Rocas de Mar"]),
+    new Baker(firstName: "Joan", lastName: "Roca"),
+    new FirstChef(firstName: "Martin", lastName: "Berasategi", dishes: ["Torrija"]),
 ]
 
-users.each { user -> println("UserName is ${user.userName()}") }
+users.each { user ->
+    if (user instanceof FirstChef) {
+        println("Username is ${user.userName()}")
+        user.dishes.each { d -> println("  - ${d}") }
+    } else if (user instanceof Baker) {
+        println("Username is ${user.userName()}")
+        user.bake()
+    }
+}

```

Run the final script:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 05_inheritance.groovy
Username is fadria
  - Locura
Username is dgarcia
  - Mojama
Username is jcruz
  - Rocas de Mar
Username is jroca
Dessert ready
Username is mberasategi
  - Torrija

```

> **OOP Design Note:** Using `instanceof` is handy when subclasses have completely different properties, while true polymorphism defines an `abstract void performDuty()` method on `User` and overrides it in `FirstChef` and `Baker` so the loop simply calls `user.performDuty()` without conditional type checks.
