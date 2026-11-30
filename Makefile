
CC = gcc
CXX = g++
AR = ar

CFLAGS = -Wall -Wextra -Wpedantic -Iinclude
CXXFLAGS = -std=c++14 -Wall -Wextra -Iinclude

SRC_DIR = src
INC_DIR = include
TEST_DIR = tests
OBJ_DIR = build

# Google Test configuration
GTEST_DIR = third_party/googletest-1.14.0/googletest
GTEST_INC = $(GTEST_DIR)/include

GTEST_FLAGS = -std=c++14 -I$(GTEST_INC) -I$(GTEST_DIR) $(THREAD_FLAGS)

GTEST_LIB = $(OBJ_DIR)/libgtest.a
GTEST_MAIN_LIB = $(OBJ_DIR)/libgtest_main.a

# Operating system detection
ifeq ($(OS),Windows_NT)
    SHELL := cmd.exe
    .SHELLFLAGS := /C
    APP_EXEC = app.exe
    TEST_EXEC = test.exe
    THREAD_FLAGS =
else
    APP_EXEC = app.out
    TEST_EXEC = test.out
    THREAD_FLAGS = -pthread
endif

CXXFLAGS += -I$(GTEST_INC) $(THREAD_FLAGS)

# Source files
SRC_FILES = $(filter-out $(SRC_DIR)/main.c, $(wildcard $(SRC_DIR)/*.c))

OBJ_FILES = $(patsubst $(SRC_DIR)/%.c, $(OBJ_DIR)/%.o, $(SRC_FILES))

MAIN_OBJ = $(OBJ_DIR)/main.o

# Test files
TEST_SRC = $(wildcard $(TEST_DIR)/*.cpp)

TEST_OBJ = $(patsubst $(TEST_DIR)/%.cpp, $(OBJ_DIR)/%.o, $(TEST_SRC))

.PHONY: all run test clean

# Build main application
all: $(APP_EXEC)

$(APP_EXEC): $(OBJ_FILES) $(MAIN_OBJ)
	$(CC) $(CFLAGS) -o $@ $^

# Compile C source files
$(OBJ_DIR)/%.o: $(SRC_DIR)/%.c | $(OBJ_DIR)
	$(CC) $(CFLAGS) -c $< -o $@

# Compile C++ test files
$(OBJ_DIR)/%.o: $(TEST_DIR)/%.cpp | $(OBJ_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# Compile Google Test
$(OBJ_DIR)/gtest-all.o: $(GTEST_DIR)/src/gtest-all.cc | $(OBJ_DIR)
	$(CXX) $(GTEST_FLAGS) -c $< -o $@

# Compile Google Test main function
$(OBJ_DIR)/gtest_main.o: $(GTEST_DIR)/src/gtest_main.cc | $(OBJ_DIR)
	$(CXX) $(GTEST_FLAGS) -c $< -o $@

# Create Google Test static library
$(GTEST_LIB): $(OBJ_DIR)/gtest-all.o
	$(AR) rcs $@ $^

# Create Google Test main library
$(GTEST_MAIN_LIB): $(OBJ_DIR)/gtest_main.o
	$(AR) rcs $@ $^

# Link test executable
$(TEST_EXEC): $(OBJ_FILES) $(TEST_OBJ) $(GTEST_MAIN_LIB) $(GTEST_LIB)
	$(CXX) $(CXXFLAGS) -o $@ $^ $(THREAD_FLAGS)

# Create build directory
$(OBJ_DIR):
ifeq ($(OS),Windows_NT)
	if not exist "$(OBJ_DIR)" mkdir "$(OBJ_DIR)"
else
	mkdir -p $(OBJ_DIR)
endif

# Run application
run: all
ifeq ($(OS),Windows_NT)
	.\$(APP_EXEC)
else
	./$(APP_EXEC)
endif

# Run unit tests
test: $(TEST_EXEC)
ifeq ($(OS),Windows_NT)
	.\$(TEST_EXEC)
else
	./$(TEST_EXEC)
endif

# Remove generated files
clean:
ifeq ($(OS),Windows_NT)
	if exist "$(OBJ_DIR)" rmdir /s /q "$(OBJ_DIR)"
	if exist "$(APP_EXEC)" del /q "$(APP_EXEC)"
	if exist "$(TEST_EXEC)" del /q "$(TEST_EXEC)"
	if exist "app.out" del /q "app.out"
	if exist "test.out" del /q "test.out"
else
	rm -rf $(OBJ_DIR) $(APP_EXEC) $(TEST_EXEC)
endif
