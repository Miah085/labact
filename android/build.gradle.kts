// 1. Add the plugins block at the VERY TOP of the file
plugins {
    // This is the Android Gradle Plugin (already exists in most modern Flutter projects)
    id("com.android.application") version "8.1.0" apply false
    id("org.jetbrains.kotlin.android") version "1.8.22" apply false

    // ADD THIS LINE as requested by Firebase
    id("com.google.gms.google-services") version "4.4.4" apply false
}

// 2. Your existing allprojects block stays below
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
