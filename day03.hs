import qualified Data.Set as S

solve :: [String] -> [Int]
solve grid = [length (filter id squares), length squares]
  where
    trees = [(r, c) | (r, row) <- zip [0 :: Int ..] grid, (c, ch) <- zip [0 ..] row, ch == '#']
    forest = S.fromList trees
    squares =
        [ dy == 0
        | (x, y) <- trees, (u, v) <- trees
        , let (dx, dy) = (u - x, v - y), dx > 0, dy >= 0
        , all (`S.member` forest) [(x - dy, y + dx), (u - dy, v + dx)] ]

main :: IO ()
main = interact $ unlines . map show . solve . words
