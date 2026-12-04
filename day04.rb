def period(s)
  chars = s.chars
  (1..s.size).find do |k|
    seen = {}
    chars.each_with_index.all? do |c, i|
      c == '?' || (seen[i % k] ||= c) == c
    end
  end
end

lines = STDIN.read.split
puts lines.sum { |s| period(s) }, period(lines.join)
