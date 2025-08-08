module Lexer
  ( whitespace
  , numLit
  ) where

import Control.Monad (void)
import Numeric (readBin, readOct, readDec, readHex)
import Text.Parsec
import Text.Parsec.String (Parser)

lexeme :: Parser a -> Parser a
lexeme p = p <* whitespace

whitespace :: Parser ()
whitespace = void $ many $ oneOf " \t\n"

symbol :: Char -> Parser Char
symbol c = lexeme $ char c

literal :: String -> Parser String
literal s = lexeme $ string s

-- tokens:
             -- reg
             -- spec_imm
             -- ireg
             -- creg
             -- cond
             -- number (bin,oct,dec,hex)
             -- expression
             -- label
             -- label ref
             -- macro
  

numLit :: Parser Int
numLit = choice [numBin, numOct, numDec, numHex] <?> "number"
  where
    numBin = numParser readBin (literal "0b") (many1 $ oneOf "01")
    numOct = numParser readOct (literal "0o") (many1 $ oneOf "01234567")
    numDec = numParser readDec (optional $ literal "0d") (many1 $ oneOf "0123456789")
    numHex = numParser readHex (literal "0x") (many1 $ oneOf "0123456789abcdef")
    numParser reader prefix suffix = toint <$> parseNum
      where
        parseNum = lexeme $ try prefix *> suffix
        toint = fst . head . reader
