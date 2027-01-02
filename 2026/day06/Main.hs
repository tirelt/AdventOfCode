module Main where

import Input (readAllLines,getFileName)
import System.IO

import Data.Maybe (fromMaybe)
import qualified Data.Map.Strict as HM
import Data.List.Split (splitOneOf)
import Text.Read (readMaybe)
import Control.Monad (guard)
import qualified Data.Set as Set

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  putStrLn $ "Parse Line :" ++ show (lines' >>= parseLine)
  let idsMap = foldl' (\acc (k,conn) -> HM.insertWith Set.union k (Set.fromList conn) acc) HM.empty (lines' >>= parseLine)
      corners = fst <$> (filter (\(_,s) -> s == 2) $ map (\(k,s) -> (k,Set.size s)) $ HM.toList idsMap)
      res = breathSearch idsMap (Set.fromList corners) corners
      --connMap = foldl' (\acc (k,conn) -> HM.insertWith Set.union (Set.size conn) (Set.fromList [k]) acc) HM.empty (HM.toList idsMap) 
  putStrLn $ "Id Map: " ++ show idsMap
  putStrLn $ "Corners: " ++ show corners
  putStrLn $ "Res: " ++ show res
  --putStrLn $ "Conn Map: " ++ show connMap
  let res_1 = 0
      res_2 = 0
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2

type Connection = (Int,[Int])

parseLine :: String -> [Connection]
parseLine line = (first,rest) : rev
  where
    ids = map (fromMaybe (error "cannot parse") . readMaybe) $ splitOneOf ['-',','] line :: [Int]
    first = ids !! 0
    rest = drop 1 ids
    rev = [(id',[first]) | id' <- rest]

breathSearch :: HM.Map Int (Set.Set Int) -> Set.Set Int -> [Int] -> Int
breathSearch _ _ [] = error "invariant: should stop before"
breathSearch _ _ [a] = a 
breathSearch idsMap seen (a : q)
  | Set.null connUnseen = breathSearch idsMap seen q
  | otherwise =
    let newSeen = Set.union connUnseen seen
        newQueue = q ++ Set.toList connUnseen
    in breathSearch idsMap newSeen newQueue
  where 
    conn = fromMaybe (error "invariant: should exist") $ HM.lookup a idsMap
    connUnseen = Set.difference conn seen

