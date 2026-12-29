module Main where

import Input (readAllLines,getFileName)
import System.IO

import Data.Maybe (listToMaybe)
import Control.Exception (throwIO)
import qualified Data.Set as Set

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  line <- maybe (throwIO (userError "Missing argument")) pure (listToMaybe lines')
  let res_1 = sum $ snd <$> scanl (\acc i -> (i, dist (value (fst acc)) (value i))) ('r',0) line
      colours = Set.fromList $ line
      chain = filter (flip Set.member colours) "rvbgyo"
      res_2 = snd $ foldl' (\acc c -> (c,snd acc + dist (value (fst acc)) (value c))) ('r',(length line - length colours)*6) chain
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2

dist :: Int -> Int -> Int
dist i j= if res == 0  then 6 else res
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
