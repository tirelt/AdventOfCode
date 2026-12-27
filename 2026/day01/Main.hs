module Main where

import Input (readAllLines,getFileName)

import System.IO

main :: IO ()
main = do
  fileName <- getFileName
  lines <- withFile fileName ReadMode $ \handle -> readAllLines handle
  putStrLn "0"

