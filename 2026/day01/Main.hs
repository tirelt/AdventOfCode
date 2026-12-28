module Main where

import Input (readAllLines,getFileName,parseLines)
import qualified Data.Map.Strict as HM
import System.IO
import Data.List (sortOn)
import Data.Ord (Down(..))


main :: IO ()
main = do
  fileName <- getFileName
  lines <- withFile fileName ReadMode $ \handle -> readAllLines handle
  let nums = parseLines lines
      records = foldl' (\acc key -> HM.insertWith (+) key 1 acc) HM.empty nums
      res = product $ fst <$> (take 3 $ sortOn (Down . snd) $ HM.toList  records)
  putStrLn $ "Part 1 = " ++ show res

