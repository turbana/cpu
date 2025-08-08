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
numLit = choice (map gen config) <?> "number"
  where
    gen (reader,prefix,digits) = readNum <$> parseNum
      where
        readNum = fst . head . reader
        parseNum = lexeme $ try prefix *> suffix
        suffix = many1 $ oneOf digits
    config =
      [(readBin, string "0b", "01")
      ,(readOct, string "0o", "01234567")
      ,(readDec, (option "" $ string "0d"), "0123456789")
      ,(readHex, string "0x", "0123456789abcdef")]
