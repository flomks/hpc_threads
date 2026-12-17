cmake_minimum_required(VERSION 4.3)
project(threads C)

set(CMAKE_C_STANDARD 17)

find_package(Threads REQUIRED)

# Parallele Variante
add_executable(threads src/threads.c)
target_link_libraries(threads PRIVATE Threads::Threads)

# Sequenzielle Variante
add_executable(default src/default.c
)