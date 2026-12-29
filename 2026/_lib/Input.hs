module Input where 

import System.IO
import System.Environment (getArgs)
import Control.Exception (throwIO)
import Data.Maybe (listToMaybe)
import Text.Read (readMaybe)

readAllLines :: Handle -> IO [String]
readAllLines handle = do 
  eof <- hIsEOF handle
  if eof
      then return [] 
  else do
      line <- hGetLine handle
      rest <- readAllLines handle
      return ( line : rest )

getFileName :: IO String
getFileName = do
  args <- getArgs
  fileName <- maybe (throwIO (userError "Missing argument")) pure (listToMaybe args)
  return fileName

parseLines :: [String] -> [Int]
parseLines lines' = [x | Just x <- readMaybe <$> lines' ]
