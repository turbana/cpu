module Main (main) where

import System.Environment (getArgs)
import Text.Parsec (parse)

import Lib

main :: IO ()
main = do
    a <- getArgs
    case a of
      [str] -> either print print $ parse mainParser "" str
      _ -> error "please pass one argument with the string to parse"
