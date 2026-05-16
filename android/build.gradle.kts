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

// Correction pour la bibliothèque 'telephony' qui manque de namespace
subprojects {
    val project = this
    if (project.name == "telephony") {
        project.plugins.whenPluginAdded {
            if (this.javaClass.name.contains("com.android.build.gradle.LibraryPlugin")) {
                val androidExtension = project.extensions.findByName("android")
                if (androidExtension != null) {
                    try {
                        val method = androidExtension.javaClass.getMethod("setNamespace", String::class.java)
                        method.invoke(androidExtension, "com.shounakmulay.telephony")
                    } catch (e: Exception) {}
                }
            }
        }
    }
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}
