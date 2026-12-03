import Data.Bits
import Data.List (foldl')

solve :: [Integer] -> Int
solve rows = sum
    [ popCount (a .&. b .&. shiftR a d .&. shiftR b d)
    | d <- [1 .. length rows - 1], (a, b) <- zip rows (drop d rows) ]

main :: IO ()
main = interact $ (++ "\n") . show . solve . map encode . words
  where encode = foldl' (\n c -> 2 * n + if c == '#' then 1 else 0) 0
