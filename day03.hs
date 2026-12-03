import Data.Bits
import Data.List (foldl')
import qualified Data.Set as S

solve :: [Integer] -> Int
solve rows = sum
    [ popCount (a .&. b .&. shiftR a d .&. shiftR b d)
    | d <- [1 .. length rows - 1], (a, b) <- zip rows (drop d rows) ]

rotated :: [String] -> Int
rotated grid = length
    [ () | (x, y) <- trees, (u, v) <- trees, (x, y) /= (u, v)
    , let (dx, dy) = (u - x, v - y)
    , all (`S.member` forest) [(x - dy, y + dx), (u - dy, v + dx)] ] `div` 4
  where
    trees = [(r, c) | (r, row) <- zip [0 :: Int ..] grid, (c, ch) <- zip [0 ..] row, ch == '#']
    forest = S.fromList trees

main :: IO ()
main = interact $ \s -> let grid = words s
                       in unlines $ map show [solve (map encode grid), rotated grid]
  where encode = foldl' (\n c -> 2 * n + if c == '#' then 1 else 0) 0
