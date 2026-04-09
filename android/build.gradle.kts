plugins {
    // Hayaan nating si Flutter ang mamahala sa AGP versions
    id("com.android.application") apply false
    id("com.android.library") apply false
    
    // Eto ang i-update natin base sa error message mo:
    id("org.jetbrains.kotlin.android") version "2.2.20" apply false
    
    // Google Services para sa Firebase
    id("com.google.gms.google-services") version "4.3.15" apply false 
}
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// ... yung build directory logic mo dito pababa
allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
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