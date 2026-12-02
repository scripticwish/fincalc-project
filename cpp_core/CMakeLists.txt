cmake_minimum_required(VERSION 3.16)
project(FinCalcCore VERSION 1.0 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD 17)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Библиотека бизнес-логики (ядро)
add_library(finance_core STATIC
    src/finance_core.cpp
    include/finance_core.hpp
)
target_include_directories(finance_core PUBLIC include)

# Консольное демо-приложение
add_executable(fincalc_cli src/main.cpp)
target_link_libraries(fincalc_cli PRIVATE finance_core)

# Подключение GoogleTest через FetchContent
include(FetchContent)
FetchContent_Declare(
    googletest
    URL https://github.com/google/googletest/archive/refs/tags/v1.14.0.zip
)
# Для Windows (Visual Studio): не перезаписывать настройки CRT
set(gtest_force_shared_crt ON CACHE BOOL "" FORCE)
FetchContent_MakeAvailable(googletest)

enable_testing()

add_executable(finance_tests tests/test_finance_core.cpp)
target_link_libraries(finance_tests PRIVATE finance_core GTest::gtest_main)

include(GoogleTest)
gtest_discover_tests(finance_tests)
