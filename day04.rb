def period(s)
  (1..s.size).find do |k|
    seen = {}
    s.chars.each_with_index.all? do |c, i|
      c == '?' || (seen[i % k] ||= c) == c
    end
  end
end

puts STDIN.read.split.sum { |s| period(s) }
