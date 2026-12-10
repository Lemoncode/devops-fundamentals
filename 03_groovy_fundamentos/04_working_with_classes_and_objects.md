# Working with Classes and Objects

We've achieved a first level of encapsulation using subroutines. However, you won't go very far before needing the next level of organization: grouping related data and behavior together inside **classes**.

In our previous example, we maintained two parallel arrays of first and last names. That is a prime candidate for a `User` class with two properties—eliminating the risk of arrays getting out of sync or having mismatched lengths.

Classes in Groovy look very similar to Java and C#. You declare a class with the `class` keyword and define properties directly inside the class body:

- Move beyond basic subroutine encapsulation
- Group related data and behavior into classes
- Replace fragile parallel arrays with an array of objects
- Familiar syntax for Java and C# developers

```groovy
class User {
    // Properties and methods go here
}

User user = new User()

```

> **How Groovy Properties Work:** Unlike Java—where fields without an access modifier default to package-private—Groovy treats fields without a visibility modifier (such as `String firstName`) as **properties**. Groovy automatically generates a `private` backing field, `public` getter and setter methods, and a named-argument constructor (`new User(firstName: "Jaime", lastName: "Salas")`).

---

## Demo: Working with Classes and Objects

Create `playground/04_working_with_classes_and_objects.groovy`, starting from our previous demo code:

```groovy
String getUserName(String firstName, String lastName) {
    return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
}

assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"

void printCredentials(cred) {
    println("UserName is ${cred}")
}

String[] firstNames = ["Ferra", "Dani", "Jordi", "Joan", "Martin"]
String[] lastNames = ["Adria", "Garcia", "Cruz", "Roca", "Berasategi"]

for (int i = 0; i < firstNames.size(); i++) {
    printCredentials(
        getUserName(firstNames[i], lastNames[i])
    )
}

```

### 1. Define the `User` Class

Add the `User` class with `firstName` and `lastName` properties at the top of the file:

```diff
+class User {
+    String firstName
+    String lastName
+}
+
 String getUserName(String firstName, String lastName) {
     return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
 }
 
 assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"
 
 void printCredentials(cred) {
     println("UserName is ${cred}")
 }
 
 String[] firstNames = ["Ferra", "Dani", "Jordi", "Joan", "Martin"]
 String[] lastNames = ["Adria", "Garcia", "Cruz", "Roca", "Berasategi"]
 
 for (int i = 0; i < firstNames.size(); i++) {
     printCredentials(
         getUserName(firstNames[i], lastNames[i])
     )
 }

```

Execute the script to verify that it compiles and runs:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 04_working_with_classes_and_objects.groovy
UserName is fadria
UserName is dgarcia
UserName is jcruz
UserName is jroca
UserName is mberasategi

```

### 2. Move Behavior into the Class

Now encapsulate the username generation logic inside `User` (using standard `camelCase` method naming: `userName()`):

```diff
 class User {
     String firstName
     String lastName
+
+    public String userName() {
+        return buildUserName(this.firstName, this.lastName)
+    }
+
+    private String buildUserName(String firstName, String lastName) {
+        return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
+    }
 }
 
-String getUserName(String firstName, String lastName) {
-    return firstName.substring(0, 1).toLowerCase() + lastName.toLowerCase()
-}
-
-assert getUserName("Jaime", "Salas") == "jsalas" : "getUserName isn't working"
-
-void printCredentials(cred) {
-    println("UserName is ${cred}")
-}
+assert new User(firstName: "Jaime", lastName: "Salas").userName() == "jsalas" : "userName() isn't working"
 
 String[] firstNames = ["Ferra", "Dani", "Jordi", "Joan", "Martin"]
 String[] lastNames = ["Adria", "Garcia", "Cruz", "Roca", "Berasategi"]
 
 for (int i = 0; i < firstNames.size(); i++) {
-    printCredentials(
-        getUserName(firstNames[i], lastNames[i])
-    )
+    User u = new User(firstName: firstNames[i], lastName: lastNames[i])
+    println("UserName is ${u.userName()}")
 }

```

### 3. Replace Parallel Arrays with a Single `User[]` Array

Finally, eliminate the two parallel arrays and instantiate a single array of `User` objects:

```diff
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
 
 assert new User(firstName: "Jaime", lastName: "Salas").userName() == "jsalas" : "userName() isn't working"
 
-String[] firstNames = ["Ferra", "Dani", "Jordi", "Joan", "Martin"]
-String[] lastNames = ["Adria", "Garcia", "Cruz", "Roca", "Berasategi"]
+User[] users = [
+    new User(firstName: "Ferra", lastName: "Adria"),
+    new User(firstName: "Dani", lastName: "Garcia"),
+    new User(firstName: "Jordi", lastName: "Cruz"),
+    new User(firstName: "Joan", lastName: "Roca"),
+    new User(firstName: "Martin", lastName: "Berasategi"),
+]
 
-for (int i = 0; i < firstNames.size(); i++) {
-    User u = new User(firstName: firstNames[i], lastName: lastNames[i])
-    println("UserName is ${u.userName()}")
+for (int i = 0; i < users.size(); i++) {
+    println("UserName is ${users[i].userName()}")
 }

```

Run the refactored script:

```bash
$ docker run --rm -v "$PWD":/home/groovy/scripts -w /home/groovy/scripts groovy:4.0-jdk21 groovy 04_working_with_classes_and_objects.groovy
UserName is fadria
UserName is dgarcia
UserName is jcruz
UserName is jroca
UserName is mberasategi

```

> **Jenkins Pipeline Tip:** When defining custom classes in a `Jenkinsfile` or Jenkins Shared Library, implement `Serializable` (`class User implements Serializable`) so Jenkins can persist object state across pipeline stages without throwing a `NotSerializableException`.
