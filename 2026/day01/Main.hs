module Main where

import Input (readAllLines,getFileName,parseLines)
import qualified Data.Map.Strict as HM
import System.IO


main :: IO ()
main = do
  fileName <- getFileName
  lines <- withFile fileName ReadMode $ \handle -> readAllLines handle
  let nums = parseLines lines
      records = foldl' (\acc key -> HM.insertWith (+) key 1 acc) HM.empty nums
      (res,_) = foldl' (\(max_k,max_v) (k,v) -> if v > max_v then (k,v) else (max_k,max_v)) (0,0) (HM.toList records)
  putStrLn $ "Part 1 = " ++ show res

