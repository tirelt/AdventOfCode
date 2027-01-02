module Main where

import Input (readAllLines,getFileName)
import System.IO

import Data.Maybe (fromMaybe)
import qualified Data.Map.Strict as HM
import Data.List.Split (splitOneOf)
import Text.Read (readMaybe)
import qualified Data.Set as Set
import Data.List (transpose)

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  --putStrLn $ "Parse Line :" ++ show (lines' >>= parseLine)
  let idsMap = foldl' (\acc (k,conn) -> HM.insertWith Set.union k (Set.fromList conn) acc) HM.empty (lines' >>= parseLine)
      corners = fst <$> (filter (\(_,s) -> s == 2) $ map (\(k,s) -> (k,Set.size s)) $ HM.toList idsMap)
      res_1 = breathSearch idsMap (Set.fromList corners) corners
      target = 2026
      inputs = [(1,(47,30)),(2,(29,59)),(3,(56,35))]
      cornerCoords = getCorners inputs
      inputToCorner = distCorners cornerCoords inputs
      distByCorner = transpose $ snd <$> inputToCorner 
      contours = map (\(i,dists) -> 
        findContours idsMap (Set.fromList [i]) 0 (maximum dists) (HM.fromList [(0,Set.fromList [i])])
        ) inputToCorner
      corners' = map (\dists -> foldl1 Set.intersection $ fromMaybe (error "nani") <$> zipWith HM.lookup dists contours) distByCorner
      res = map (\x -> breathSearchDepth idsMap (Set.fromList [x]) [x] 0 target) (map (\x-> Set.toList x !! 0) corners')
      a = foldl1 (Set.intersection) $ map (\((x,y),(d,_)) -> Set.fromList $ concat [[(x+z,y+(d-z)), (x-z,y+(d-z)), (x+z,y-(d-z)),(x-z,y-(d-z))] | z <- [0..d]] ) $ zip cornerCoords res
      res_2 = foldl1 (\acc el -> Set.intersection acc el) (snd <$> res)

      --connMap = foldl' (\acc (k,conn) -> HM.insertWith Set.union (Set.size conn) (Set.fromList [k]) acc) HM.empty (HM.toList idsMap) 
  --putStrLn $ "Id Map: " ++ show idsMap
  putStrLn $ "CornersCoord: " ++ show cornerCoords
  putStrLn $ "InputToCorners: " ++ show inputToCorner
  putStrLn $ "Corners': " ++ show distByCorner
  --putStrLn $ "Dist corners: " ++ show dist
  --putStrLn $ "Conn Map: " ++ show connMap
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show corners'
  putStrLn $ "res = " ++ show res
  putStrLn $ "Part 2 = " ++ show res_2
  putStrLn $ "Part 2 = " ++ show a

getCorners :: [(Int,(Int,Int))] -> [(Int,Int)]
getCorners l = do 
  fx <- [minimum,maximum]
  fy <- [minimum,maximum]
  return (fx xs, fy ys)
  where 
    xs = fst . snd <$> l
    ys = snd . snd <$> l

distCorners :: [(Int,Int)] -> [(Int,(Int,Int))] -> [(Int,[Int])]
distCorners corners inputs = do
  (i,(x,y)) <- inputs
  return (i,map (\(k,l) -> abs (x-k) + abs (y-l)) corners)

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

type MapIds = HM.Map Int (Set.Set Int) 
findContours :: MapIds -> Set.Set Int -> Int -> Int -> MapIds -> MapIds
findContours idsMap seen depth stop depthMap 
  | stop == depth || Set.size queue == 0 = depthMap 
  | otherwise =
    let newSeen = Set.union nextQueue seen
        newDepthMap = HM.insert (depth+1) nextQueue depthMap
    in findContours idsMap newSeen (depth + 1) stop newDepthMap
  where 
    queue = fromMaybe (error "invariant") $ HM.lookup (depth) depthMap 
    nextQueueRaw  = Set.fromList $ Set.toList queue >>= \x -> Set.toList $ fromMaybe (error "invariant: should exist") $ HM.lookup x idsMap
    nextQueue = Set.difference nextQueueRaw seen

breathSearchDepth :: HM.Map Int (Set.Set Int) -> Set.Set Int -> [Int] -> Int -> Int -> (Int,Set.Set Int)
breathSearchDepth _ _ [] _ _ = error "invariant: should stop before"
breathSearchDepth idsMap seen queue depth stop 
  | Set.member stop connUnseen = (depth+1,connUnseen)
  | otherwise =
    let newSeen = Set.union connUnseen seen
        newQueue = Set.toList connUnseen
    in breathSearchDepth idsMap newSeen newQueue (depth + 1) stop
  where 
    conn = queue >>= \x -> Set.toList $ fromMaybe (error "invariant: should exist") $ HM.lookup x idsMap
    connUnseen = Set.difference (Set.fromList conn) seen
