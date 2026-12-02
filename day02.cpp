#include <algorithm>
#include <iostream>
#include <iterator>
#include <numeric>
#include <string>

int main() {
    const std::string colors = "roygbv";
    const std::string program{std::istream_iterator<char>{std::cin}, {}};
    const auto distance = [&](const std::string& s) {
        return std::accumulate(s.begin(), s.end(), 0LL, [&](long long pos, char c) {
            return pos + (static_cast<long long>(colors.find(c)) - pos % 6 + 5) % 6 + 1;
        });
    };
    std::string rearranged;
    for (char c : std::string("rvbgyo"))
        rearranged.append(static_cast<std::size_t>(std::count(program.begin(), program.end(), c)), c);
    std::cout << distance(program) << '\n' << distance(rearranged) << '\n';
}
