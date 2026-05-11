buildscript {
    repositories {
        google()
        mavenCentral()
    }
    
    dependencies {
        classpath("com.android.tools.build:gradle:8.1.0")
        classpath("org.jetbrains.kotlin:kotlin-gradle-plugin:1.9.0")
        classpath("com.google.gms:google-services:4.3.15")
    }
}

allprojects {
    repositories {
        google()
        mavenCentral()
        maven { url = uri("https://jitpack.io") }
    }
}

val newBuildDir: Directory = rootProject.layout.buildDirectory.dir("../../build").get()
rootProject.layout.buildDirectory.value(newBuildDir)

subprojects {
    val newSubprojectBuildDir: Directory = newBuildDir.dir(project.name)
    project.layout.buildDirectory.value(newSubprojectBuildDir)
    
    // Configure Java and Kotlin compilation options for all subprojects
    afterEvaluate {
        if (project.plugins.hasPlugin("com.android.application") || 
            project.plugins.hasPlugin("com.android.library")) {
            
            project.configure<com.android.build.gradle.BaseExtension> {
                compileOptions {
                    sourceCompatibility = JavaVersion.VERSION_11
                    targetCompatibility = JavaVersion.VERSION_11
                }
            }
            
            project.tasks.withType<org.jetbrains.kotlin.gradle.tasks.KotlinCompile>().configureEach {
                kotlinOptions {
                    jvmTarget = "11"
                }
            }
        }
    }
}

subprojects {
    project.evaluationDependsOn(":app")
}

tasks.register<Delete>("clean") {
    delete(rootProject.layout.buildDirectory)
}

// Add this to force specific versions of Google Play Services
configurations.all {
    resolutionStrategy {
        // Force specific versions of Google Play Services
        force("com.google.android.gms:play-services-base:18.2.0")
        force("com.google.android.gms:play-services-basement:18.2.0")
        force("com.google.android.gms:play-services-tasks:18.0.2")
        force("com.google.android.gms:play-services-mlkit-document-scanner:16.0.0")
        
        // Force specific versions of Firebase
        force("com.google.firebase:firebase-common:20.3.3")
        force("com.google.firebase:firebase-common-ktx:20.3.3")
        
        // Force specific versions of ML Kit
        force("com.google.mlkit:common:18.7.0")
        force("com.google.mlkit:document-scanner:16.0.0")
    }
}
