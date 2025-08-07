module Main (main) where

import System.Environment (getArgs)

import Parser

main :: IO ()
main = do
  args <- getArgs
  case args of
    [file] -> parseFile file
    _ -> error "pass filename to parse"
