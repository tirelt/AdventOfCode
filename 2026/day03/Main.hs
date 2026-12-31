module Main where
import Input (readAllLines,getFileName)
import System.IO

import qualified Data.Map.Strict as HM
import Data.Maybe (fromMaybe,listToMaybe)
import Data.Array.Unboxed as UA
import Control.Monad (guard)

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
      byRow = foldr (\c acc -> insertTree c acc) HM.empty  trees
      res_1 =  sum $ (length . findSquare_1 mapTrees byRow i_max) <$> trees
      res_2 =  sum $ (length . findSquare_2 mapTrees byRow (i_max,j_max)) <$> trees
  putStrLn $ "Part 1 = " ++ show res_1
  putStrLn $ "Part 2 = " ++ show res_2

getSizeInput :: [String] -> (Int,Int)
getSizeInput lines' = (length lines',length firstLines)
  where 
    firstLines = fromMaybe (error "Empty first line") $ listToMaybe lines' 

findSquare_1 :: UArray (Int, Int) Bool -> MapC -> Int -> Coord -> [()]
findSquare_1 mapTrees byRow i_max (i,j) = do
  let toCheckR = filter (\(_,l)-> l > j) $ fromMaybe [] $ HM.lookup i byRow
  (_,l) <- toCheckR
  let offset = l - j 
  guard (i + offset < i_max && mapTrees UA.! (i+offset,j) && mapTrees UA.! (i+offset,l))
  return ()
    
findSquare_2 :: UArray (Int, Int) Bool -> MapC -> Coord -> Coord -> [()]
findSquare_2 mapTrees byRow (i_max,j_max) (i,j) = do
  k <- [i..i_max-1]
  let toCheckR = filter (\(_,l)-> l > j) $ fromMaybe [] $ HM.lookup k byRow
  (m,n) <- toCheckR
  let i_offset = m - i;j_offset = n - j
      (o,p) = (m+j_offset,n-i_offset) 
      (q,r) = (i+j_offset,j-i_offset)
  guard (o >= 0 && o < i_max && p >= 0 && p < j_max && q >= 0 && q < i_max && r >= 0 && r < j_max)
  guard (mapTrees UA.! (o,p) && mapTrees UA.! (q,r))
  return ()

insertTree :: Coord -> MapC-> MapC
insertTree (i,j) byRow = HM.insertWith (++) i [(i,j)] byRow

processLines :: [String] -> [Coord]
processLines grid = [ (i, j) | (i, row) <- zip [0..] grid, (j, '#') <- zip [0..] row]
