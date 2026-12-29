/*
 * YosemiteCppTool — Real-world OS X 10.10-only C++11 CLI utility.
 *
 * Exercises C++11 std::time_get<char>, std::time_get<wchar_t>, std::get_time,
 * std::put_time, std::thread, and <chrono> compiled with -stdlib=libc++ on
 * OS X 10.10 (referencing libc++.1.dylib __time_get_c_storage symbols added
 * in Yosemite).
 */

#include <chrono>
#include <ctime>
#include <iomanip>
#include <iostream>
#include <locale>
#include <sstream>
#include <string>
#include <thread>

int main()
{
    std::cout << "YosemiteCppTool (OS X 10.10 C++11 libc++ app) starting...\n";

    std::locale c_loc("C");
    std::istringstream iss("2014-10-16 14:35:20");
    iss.imbue(c_loc);
    std::tm parsed = {};
    iss >> std::get_time(&parsed, "%Y-%m-%d %H:%M:%S");
    if (iss.fail() || parsed.tm_year != 114 || parsed.tm_mon != 9 || parsed.tm_mday != 16) {
        std::cerr << "FAIL: std::get_time<char> failed\n";
        return 1;
    }

    const auto &tg_narrow = std::use_facet<std::time_get<char>>(c_loc);
    std::string weekday_in = "Thursday";
    std::istringstream ws(weekday_in);
    ws.imbue(c_loc);
    std::tm wd = {};
    std::ios_base::iostate st = std::ios_base::goodbit;
    tg_narrow.get_weekday(std::istreambuf_iterator<char>(ws),
                          std::istreambuf_iterator<char>(), ws, st, &wd);
    if ((st & std::ios_base::failbit) != 0 || wd.tm_wday != 4) {
        std::cerr << "FAIL: std::time_get<char>::get_weekday failed\n";
        return 1;
    }

    const auto &tg_wide = std::use_facet<std::time_get<wchar_t>>(c_loc);
    std::wistringstream wms(L"October");
    wms.imbue(c_loc);
    std::tm wm = {};
    std::ios_base::iostate wst = std::ios_base::goodbit;
    tg_wide.get_monthname(std::istreambuf_iterator<wchar_t>(wms),
                          std::istreambuf_iterator<wchar_t>(), wms, wst, &wm);
    if ((wst & std::ios_base::failbit) != 0 || wm.tm_mon != 9) {
        std::cerr << "FAIL: std::time_get<wchar_t>::get_monthname failed\n";
        return 1;
    }

    std::ostringstream oss;
    oss.imbue(c_loc);
    oss << std::put_time(&parsed, "%Y-%m-%d");
    if (oss.str() != "2014-10-16") {
        std::cerr << "FAIL: std::put_time mismatch: " << oss.str() << "\n";
        return 1;
    }

    int worker_result = 0;
    std::thread t([&]() {
        std::this_thread::sleep_for(std::chrono::milliseconds(5));
        worker_result = 42;
    });
    t.join();
    if (worker_result != 42) {
        std::cerr << "FAIL: std::thread result mismatch\n";
        return 1;
    }

    std::cout << "YosemiteCppTool: ALL CHECKS PASSED\n";
    return 0;
}
