#!/bin/bash

# ============================================
# Build Script for Spring MVC Test Application
# ============================================

APP_NAME="Projet_Sante2"

SRC_DIR="src/main/java"
RESOURCES_DIR="src/main/resources"
WEB_DIR="src/main/webapp"

BUILD_DIR="build"
PROJECT_LIB="lib"

# TOMCAT_LIB="/home/bryan/Softwares/Tomcat/tomcat-10/lib"
# TOMCAT_WEBAPPS="/home/bryan/Softwares/Tomcat/tomcat-10/webapps"
# TOMCAT_BIN="/home/bryan/Softwares/Tomcat/tomcat-10/bin"


TOMCAT_LIB="/home/itu/Softwares/apache/apache-tomcat-10.1.40/lib"
TOMCAT_WEBAPPS="/home/itu/Softwares/apache/apache-tomcat-10.1.40/webapps"
TOMCAT_BIN="/home/itu/Softwares/apache/apache-tomcat-10.1.40/bin"


JDBC="E:/Dossier_Bryan/ITU/tools/mysql.jar"

# ============================================
# Java
# ============================================

JAVA_HOME="C:/Program Files/Java/jdk-23"
export PATH="$JAVA_HOME/bin:$PATH"

echo ""
echo "============================================"
echo "Building $APP_NAME"
echo "============================================"
echo ""

# ============================================
# Check required commands
# ============================================

for cmd in java javac jar; do
    if ! command -v "$cmd" >/dev/null 2>&1; then
        echo "ERROR: $cmd not found."
        exit 1
    fi
done

# ============================================
# Clean build directory
# ============================================

echo "Cleaning build directory..."

rm -rf "$BUILD_DIR"

mkdir -p "$BUILD_DIR/WEB-INF/classes"
mkdir -p "$BUILD_DIR/WEB-INF/lib"
mkdir -p "$BUILD_DIR/WEB-INF/views"

# ============================================
# Find Java source files
# ============================================

echo ""
echo "Finding Java source files..."

find "$SRC_DIR" -name "*.java" > sources.txt

if [ ! -s sources.txt ]; then
    echo "ERROR: No Java source files found."
    exit 1
fi

# ============================================
# Build classpath
# ============================================

echo "Building classpath..."

CLASSPATH="$TOMCAT_LIB/servlet-api.jar"

# Add JDBC
if [ -f "$JDBC" ]; then
    CLASSPATH="$CLASSPATH:$JDBC"
fi

# Add all Tomcat JARs
for jar in "$TOMCAT_LIB"/*.jar; do
    [ -f "$jar" ] && CLASSPATH="$CLASSPATH:$jar"
done

# Add project JARs
if ls "$PROJECT_LIB"/*.jar >/dev/null 2>&1; then
    for jar in "$PROJECT_LIB"/*.jar; do
        [ -f "$jar" ] && CLASSPATH="$CLASSPATH:$jar"
    done
fi

# ============================================
# Compile Java
# ============================================

echo ""
echo "Compiling Java files..."

javac -parameters -cp "$CLASSPATH" -d "$BUILD_DIR/WEB-INF/classes" @sources.txt

if [ $? -ne 0 ]; then
    echo ""
    echo "============================================"
    echo "Compilation FAILED!"
    echo "============================================"
    rm -f sources.txt
    exit 1
fi

echo "Compilation successful."

rm -f sources.txt

# ============================================
# Copy resources
# ============================================

echo ""
echo "Copying resources..."

if [ -d "$RESOURCES_DIR" ]; then
    cp -r "$RESOURCES_DIR"/* "$BUILD_DIR/WEB-INF/classes/"
else
    echo "WARNING: No resources directory found."
fi

# ============================================
# Verify application.xml
# ============================================

if [ -f "$BUILD_DIR/WEB-INF/classes/application.xml" ]; then
    echo "application.xml successfully copied."
else
    echo "ERROR: application.xml was NOT copied!"
    exit 1
fi

# ============================================
# Copy web files
# ============================================

echo ""
echo "Copying web files..."

if [ -d "$WEB_DIR" ]; then
    cp -r "$WEB_DIR"/* "$BUILD_DIR/"
else
    echo "ERROR: Web directory not found:"
    echo "$WEB_DIR"
    exit 1
fi

# ============================================
# Verify web.xml
# ============================================

if [ -f "$BUILD_DIR/WEB-INF/web.xml" ]; then
    echo "web.xml successfully copied."
else
    echo "ERROR: web.xml was NOT copied!"
    exit 1
fi

# ============================================
# Check JSP views
# ============================================

echo ""
echo "Checking JSP views..."

if [ -d "$WEB_DIR/WEB-INF/views" ]; then
    echo "JSP views found."
else
    echo "WARNING: No WEB-INF/views directory found."
fi

# ============================================
# Copy JARs into WEB-INF/lib
# ============================================

echo ""
echo "Copying JAR files to WEB-INF/lib..."

# JDBC
if [ -f "$JDBC" ]; then
    cp -f "$JDBC" "$BUILD_DIR/WEB-INF/lib/"
fi

# Project JARs
if ls "$PROJECT_LIB"/*.jar >/dev/null 2>&1; then
    for jar in "$PROJECT_LIB"/*.jar; do
        [ -f "$jar" ] && cp -f "$jar" "$BUILD_DIR/WEB-INF/lib/"
    done
fi

# ============================================
# Count JARs
# ============================================

echo ""
echo "JAR files in WEB-INF/lib:"
ls -1 "$BUILD_DIR/WEB-INF/lib/"*.jar 2>/dev/null

# ============================================
# Create WAR
# ============================================

echo ""
echo "Creating WAR file..."

rm -f "$BUILD_DIR/$APP_NAME.war"

cd "$BUILD_DIR" || exit 1
jar -cvf "$APP_NAME.war" *
if [ $? -ne 0 ]; then
    cd ..
    echo ""
    echo "ERROR: WAR creation failed!"
    exit 1
fi
cd ..

echo ""
echo "WAR created successfully."

# ============================================
# Verify WAR contents
# ============================================

echo ""
echo "============================================"
echo "Verifying WAR contents"
echo "============================================"

jar tf "$BUILD_DIR/$APP_NAME.war" > war_contents.txt

if grep -q "WEB-INF/web.xml" war_contents.txt; then
    echo "OK: WEB-INF/web.xml found in WAR."
else
    echo "ERROR: WEB-INF/web.xml is missing from WAR!"
    rm -f war_contents.txt
    exit 1
fi

if grep -q "WEB-INF/classes/application.xml" war_contents.txt; then
    echo "OK: WEB-INF/classes/application.xml found in WAR."
else
    echo "ERROR: WEB-INF/classes/application.xml is missing from WAR!"
    rm -f war_contents.txt
    exit 1
fi

rm -f war_contents.txt

# ============================================
# Deploy WAR to Tomcat
# ============================================

echo ""
echo "Deploying WAR to Tomcat..."

cp -f "$BUILD_DIR/$APP_NAME.war" "$TOMCAT_WEBAPPS/"
if [ $? -ne 0 ]; then
    echo "ERROR: Failed to copy WAR to Tomcat."
    exit 1
fi

echo "WAR deployed successfully."

# ============================================
# Restart Tomcat
# ============================================

echo ""
echo "============================================"
echo "Restarting Tomcat"
echo "============================================"

cd "$TOMCAT_BIN" || exit 1

./shutdown.sh

sleep 5

./startup.sh

cd - > /dev/null

# ============================================
# Done
# ============================================

echo ""
echo "============================================"
echo "Deployment complete!"
echo "============================================"
echo ""
echo "Application:"
echo "http://localhost:8080/$APP_NAME/"
echo ""
echo "WAR:"
echo "$TOMCAT_WEBAPPS/$APP_NAME.war"
echo ""
echo "============================================"