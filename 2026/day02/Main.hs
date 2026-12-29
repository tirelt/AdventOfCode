module Main where

import Input (readAllLines,getFileName)
import System.IO

import Data.Maybe (listToMaybe)
import Control.Exception (throwIO)

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  line <- maybe (throwIO (userError "Missing argument")) pure (listToMaybe lines')
  let res_1 = sum $ snd <$> scanl (\acc i -> (i, dist (value (fst acc)) (value i))) ('r',0) line
  putStrLn $ "Part 1 = " ++ show res_1

dist :: Int -> Int -> Int
dist i j = if res == 0 then 6 else res
  where
    res = (j - i) `mod` 6

value :: Char -> Int
value 'r' = 0
value 'o' = 1
value 'y' = 2
value 'g' = 3
value 'b' = 4
value 'v' = 5
value _ = error "unreachable"
