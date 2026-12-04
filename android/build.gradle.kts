plugins {
    id("com.diffplug.spotless") version "8.12.0"
}

allprojects {
    repositories {
        // Flutter engine artifacts come from the repository added by the Flutter SDK.
        google {
            content { excludeGroup("io.flutter") }
        }
        mavenCentral {
            content { excludeGroup("io.flutter") }
        }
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

    listOf("com.android.application", "com.android.library").forEach { androidPlugin ->
        pluginManager.withPlugin(androidPlugin) {
            dependencies.constraints.add("implementation", "androidx.lifecycle:lifecycle-runtime-ktx:2.11.1") {
                because("Lifecycle 2.7 bundles lint checks that are incompatible with AGP 9.5")
            }
        }
    }

    pluginManager.withPlugin("com.android.library") {
        dependencies.constraints.add("testImplementation", "org.robolectric:robolectric:4.18.1") {
            because("Android plugin unit tests need a Robolectric runner that supports Java 25")
        }
        dependencies.constraints.add("testImplementation", "junit:junit:4.13.2") {
            because("Robolectric's runner requires JUnit 4.13's filtered child list")
        }
    }
}
subprojects {
    project.evaluationDependsOn(":app")
}

tasks.named<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

spotless {
    kotlin {
        target("app/src/**/voice/*.kt")
        ktfmt("0.64").googleStyle()
    }
}
