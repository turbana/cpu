module Parser
  ( parseFile
  ) where

import Text.Parsec

import Lexer


mainParser = whitespace *> numLit <* eof

parseFile :: String -> IO ()
parseFile file = do
  contents <- readFile file
  either print print $ parse mainParser file contents
