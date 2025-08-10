module Main (main) where

import System.Environment (getArgs)

import Parser (parseFile)

main :: IO ()
main = do
  args <- getArgs
  case args of
    [file] -> do
      contents <- readFile file
      case parseFile file contents of
        Left e -> print e
        Right toks -> mapM_ print toks
    _ -> error "pass filename to parse"
