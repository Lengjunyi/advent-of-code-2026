#include <iostream>
#include <iterator>
#include <numeric>
#include <string>

int main() {
    const std::string colors = "roygbv";
    const std::string program{std::istream_iterator<char>{std::cin}, {}};
    std::cout << std::accumulate(program.begin(), program.end(), 0LL,
        [&](long long pos, char c) {
            return pos + (static_cast<long long>(colors.find(c)) - pos % 6 + 5) % 6 + 1;
        }) << '\n';
}
