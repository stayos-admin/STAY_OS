allprojects {
    repositories {
        google()
        mavenCentral()
    }
}

// Custom Build Directory Logic
val newBuildDir: Directory =
    rootProject.layout.buildDirectory
        .dir("../../build")
        .get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
}

// Project Dependencies
subprojects {
    project.evaluationDependsOn(":app")
}

// Force all Android plugins to compile with SDK 36 (fixes lStar error)
subprojects {
    plugins.whenPluginAdded {
        if (this is com.android.build.gradle.LibraryPlugin) {
            the<com.android.build.gradle.LibraryExtension>().compileSdk = 36
        }
    }
}

// Clean Task
tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}