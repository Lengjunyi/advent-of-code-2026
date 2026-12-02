#include <algorithm>
#include <iostream>
#include <iterator>
#include <numeric>
#include <string>

int main() {
    const std::string colors = "roygbv", order = "rvbgyo";
    std::string program{std::istream_iterator<char>{std::cin}, {}};
    const auto distance = [&](const std::string& s) {
        return std::accumulate(s.begin(), s.end(), 0LL, [&](long long pos, char c) {
            return pos + (static_cast<long long>(colors.find(c)) - pos % 6 + 5) % 6 + 1;
        });
    };
    std::cout << distance(program) << '\n';
    std::sort(program.begin(), program.end(), [&](char a, char b) { return order.find(a) < order.find(b); });
    std::cout << distance(program) << '\n';
}
