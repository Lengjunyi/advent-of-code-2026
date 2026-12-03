import qualified Data.Set as S

solve :: [String] -> [Int]
solve grid = map (`div` 4) [length (filter id squares), length squares]
  where
    trees = [(r, c) | (r, row) <- zip [0 :: Int ..] grid, (c, ch) <- zip [0 ..] row, ch == '#']
    forest = S.fromList trees
    squares =
        [ dx == 0 || dy == 0
        | (x, y) <- trees, (u, v) <- trees, (x, y) /= (u, v)
        , let (dx, dy) = (u - x, v - y)
        , all (`S.member` forest) [(x - dy, y + dx), (u - dy, v + dx)] ]

main :: IO ()
main = interact $ unlines . map show . solve . words
