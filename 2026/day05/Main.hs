module Main where

import Input (readAllLines,getFileName)
import Data.Maybe (fromMaybe,listToMaybe)
import System.IO

import Data.List.Split (splitOn)
import Data.Char (digitToInt)
import Text.Read (readMaybe)
import qualified Data.Set as Set

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  let line = fromMaybe (error "empty") $ listToMaybe lines'
      buttons_str = splitOn [' '] line 
      buttons = buttonMatch <$> buttons_str 
      res_1 = sum $ foldl' (\acc _ -> Set.union acc (Set.fromList (buttons <*> Set.toList acc))) (Set.fromList [0]) [1..3 :: Int]
      res_2 = computeRes_2 1 buttons [0]
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2

computeRes_2 :: Int ->[(Int -> Int)] -> [Int] -> Int 
computeRes_2 prev_n buttons acc = if next_n == prev_n then sum acc else computeRes_2 next_n buttons nextAcc
  where
    nextAcc = filter (<10000) $ Set.toList . Set.fromList $ buttons <*> acc
    next_n = length nextAcc

buttonMatch :: String -> (Int -> Int)
buttonMatch "[bksp]" = (`div` 10)
buttonMatch ['[',a,']'] = \x -> x * 10 + digitToInt a
buttonMatch ['[','*',a,']'] = (* digitToInt a)
buttonMatch ['[','/',a,']'] = (`div` digitToInt a)
buttonMatch ['[',a,'-','>',b,']'] = replace a b 
buttonMatch "[oct]" = octal 
buttonMatch button = error $ "unmatched button: " ++ button

octal :: Int -> Int
octal 0 = 0
octal remainder = r + 10 * octal q
  where 
    (q, r) = quotRem remainder 8

replace :: Char -> Char -> Int -> Int
replace a b curr = res
  where
    curr_str = show curr
    new_str = map (\x -> if x == a then b else x) curr_str
    res = fromMaybe (error "impossible") (readMaybe new_str)

