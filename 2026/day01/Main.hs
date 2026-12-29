module Main where

import Input (readAllLines,getFileName,parseLines)
import qualified Data.Map.Strict as HM
import System.IO

import Data.List (sortOn)
import Data.Ord (Down(..))


main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  let nums = parseLines lines'
      records = foldl' (\acc key -> HM.insertWith (+) key (1 :: Int) acc) HM.empty nums
      res_1 = product $ fst <$> (take 3 $ sortOn (Down . snd) $ HM.toList  records)
      res_2 = product $ fst <$> (take 3 $ sortOn snd $ HM.toList  records)
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2

