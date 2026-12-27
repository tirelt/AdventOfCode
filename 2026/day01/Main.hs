import System.IO
import System.Environment (getArgs)
import Data.List (head)

main :: IO ()
main = do
  args <- getArgs
  withFile "test" ReadMode $ \handle -> do
    firstLine <- hGetLine handle
    putStrLn $ "First Line: " ++ firstLine
  putStrLn $ head args

