CXX := g++
CXXFLAGS := -O3 -Wall -Wextra -std=c++17 -pthread -Iinc

# Directories
SRC_DIR := src
INC_DIR := inc
APPS_DIR := apps
BUILD_DIR := build

# Shared OOP files in src/ (will compile if they exist)
SHARED_SRCS := $(wildcard $(SRC_DIR)/*.cpp)
SHARED_OBJS := $(patsubst $(SRC_DIR)/%.cpp, $(BUILD_DIR)/%.o, $(SHARED_SRCS))

# Target Executables
CLIENT_BIN := $(BUILD_DIR)/client
SERVER_BIN := $(BUILD_DIR)/server

# Phony targets so Make doesn't confuse them with files
.PHONY: all client server clean

# Default target when you just type "make"
all: client server

# Individual targets
client: $(CLIENT_BIN)
server: $(SERVER_BIN)

# Linking the Client using the apps folder
$(CLIENT_BIN): $(APPS_DIR)/client_main.cpp $(SHARED_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@
	@echo "Client built successfully at $@"

# Linking the Server using the apps folder
$(SERVER_BIN): $(APPS_DIR)/server_main.cpp $(SHARED_OBJS) | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) $^ -o $@
	@echo "Server built successfully at $@"

# Compiling any .cpp file to a .o object file
$(BUILD_DIR)/%.o: $(SRC_DIR)/%.cpp | $(BUILD_DIR)
	$(CXX) $(CXXFLAGS) -c $< -o $@

# Ensure the build directory exists
$(BUILD_DIR):
	mkdir -p $(BUILD_DIR)

# Clean up build artifacts
clean:
	rm -rf $(BUILD_DIR)
	@echo "Cleaned build directory"
