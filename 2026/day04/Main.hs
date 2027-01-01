module Main where

import Input (readAllLines,getFileName,parseLines)
import qualified Data.Map.Strict as HM
import System.IO

import Data.List (sortOn)
import Data.Ord (Down(..))
import Data.List (find)
import Data.Maybe (fromMaybe)
import Data.List.Split (chunksOf)


main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  putStrLn $ "Line: " ++ show lines'
  putStrLn $ "findRepead: " ++ show (map findRepeat lines')
  let line = "o??v???y"
      start = take 1 line
      toCheck = drop 1 $ chunksOf 1 line
      chunk = "v"
  putStrLn $ "start: " ++ show (start)
  putStrLn $ "start: " ++ show (toCheck)
  putStrLn $ "start: " ++ show (check start toCheck)
  putStrLn $ show ( map (and . zipWith (\x y-> comp x y) start) toCheck)
  putStrLn $ show (scanl (\s chunk -> fix s chunk) start toCheck)
  let res_1 = sum $ map findRepeat lines'
      res_2 = 0 
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2


findRepeat :: String -> Int
findRepeat line = res
  where
    testAll = map (testRepeatN line) [1..]
    zipTestAll = zip [1..] testAll
    res =  fst $ fromMaybe (error "invariant must finish") $ find snd zipTestAll

testRepeatN :: String -> Int -> Bool
testRepeatN line n = check start toCheck
  where
    start = take n line
    toCheck = drop 1 $ chunksOf n line

check :: String -> [String] -> Bool
check _ [] = True
check start (chunk : rest) = (and $ zipWith (\x y-> comp x y) chunk start) && let newStart = fix start chunk in check newStart rest

comp :: Char -> Char -> Bool 
comp '?' _ = True
comp _ '?' = True
comp x y = x == y

fix :: String -> String -> String
fix "" _ = ""
fix _ "" = ""
fix ('?' : r) (h : q) = h : (fix r q)
fix (a : r) (_ : q) = a : (fix r q)

