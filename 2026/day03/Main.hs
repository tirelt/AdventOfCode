module Main where
import Input (readAllLines,getFileName)
import System.IO

import qualified Data.Map.Strict as HM
import Data.Maybe (fromMaybe,listToMaybe)
import Data.Array.Unboxed as UA

type Coord = (Int,Int)
type MapC = HM.Map Int [Coord]

main :: IO ()
main = do
  fileName <- getFileName
  lines' <- withFile fileName ReadMode $ \handle -> readAllLines handle
  let trees = processLines lines'
      (i_max,j_max) = getSizeInput lines'
      initMapTrees = UA.listArray ((0, 0), (i_max - 1, j_max - 1)) (repeat False) :: UA.UArray (Int, Int) Bool
      mapTrees =  initMapTrees UA.// [ (coord, True) | coord <- trees ]
      (byRow,byCol) = foldr (\c acc -> insertTree c acc) (HM.empty,HM.empty)  trees

  putStrLn $ "Lines: " ++ show lines'
  putStrLn $ "Trees: " ++ show trees
  putStrLn $ "Max: " ++ show (i_max,j_max)
  putStrLn $ "MapTree: " ++ show mapTrees
  putStrLn $ "byRow: " ++ show byRow
  putStrLn $ "byCol: " ++ show byCol
  let res_1 = sum $ map (checkTree (byRow,byCol) mapTrees i_max) trees
  putStrLn $ "Part 1 = " ++ show res_1
  --putStrLn $ "Part 2 = " ++ show 0

getSizeInput :: [String] -> (Int,Int)
getSizeInput lines' = (length lines',length firstLines)
  where 
    firstLines = fromMaybe (error "Empty first line") $ listToMaybe lines' 

checkTree :: (MapC,MapC) -> UArray (Int, Int) Bool -> Int -> Coord -> Int 
checkTree (byRow,byCol) mapTrees i_max (i,j) = res
    where 
      filter' = drop 1 . dropWhile (not . (== (i,j))) 
      toCheckR = filter' $ fromMaybe (error "") $ HM.lookup i byRow
      --toCheckC = filter' $ fromMaybe (error "") $ HM.lookup j byCol
      --res = sum [ if mapTrees UA.! (m,l) then 1 else 0 | (_,l) <- toCheckR, (m,_) <- toCheckC]
      res = sum [ if i + offset < i_max && mapTrees UA.! (i+offset,j) && mapTrees UA.! (i+offset,l) then 1 else 0 | (_,l) <- toCheckR, let offset = l-j]
    
insertTree :: Coord -> (MapC,MapC) -> (MapC,MapC)
insertTree (i,j) (byRow,byCol) = (HM.insertWith (++) i [(i,j)] byRow, HM.insertWith (++) j [(i,j)] byCol)


processLines :: [String] -> [Coord]
processLines lines' =  concat $ snd <$> scanl (\(i,_) line -> (i + 1,processLine i 0 line [])) (0,[]) lines'

processLine :: Int -> Int -> String -> [Coord] -> [Coord]
processLine _ _ [] coords = reverse coords  -- no reverse it gets reversed again in insertTree
processLine i j ('#' : rest) coords =  processLine i (j+1) rest ((i,j) : coords)
processLine i j ('.' : rest) coords =  processLine i (j+1) rest coords
processLine _ _ _ _ = error "Impossible case"
