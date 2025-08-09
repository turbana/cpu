module Lexer
  ( whitespace
  , numLit
  , regLit
  , cregLit
  ) where

import Control.Monad (void)
import Data.Char (ord)
import Numeric (readBin, readOct, readDec, readHex)
import Text.Parsec
import Text.Parsec.String (Parser)

lexeme :: Parser a -> Parser a
lexeme p = p <* whitespace

whitespace :: Parser ()
whitespace = void $ many $ oneOf " \t\n"

symbol :: Char -> Parser ()
symbol = void . char

symbol' :: Char -> Parser Char
symbol' = lexeme . char

literal :: String -> Parser ()
literal = void . string'

literal' :: String -> Parser String
literal' = lexeme . string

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
numLit = choice choices <?> "number"
  where
    choices =
      [unreadS . readBin <$> withPrefixS' ["0b", "0B"] "01"
      ,unreadS . readOct <$> withPrefixS' ["0o", "0O"] "01234567"
      ,unreadS . readHex <$> withPrefixS' ["0x", "0X"] "0123456789abcdefABCDEF"
      -- decimal has an optional prefix, so it needs to be last
      ,unreadS . readDec <$> withPrefixS' ["0d", "0D", ""] "0123456789"]
    unreadS [(x,"")] = x
    unreadS _ = error "failed to parse number"


regLit :: Parser Int
regLit = (readNumChar <$> withPrefixS "$" "01234567") <?> "register"


cregLit :: Parser Int
cregLit = (readNumChar <$> withPrefixS "$cr" "01234") <?> "control register"


readNumChar :: String -> Int
readNumChar (c:[]) = readNumChar' c
readNumChar _ = error "must call readNumChar with a String of length 1"

readNumChar' :: Char -> Int
readNumChar' = (subtract $ ord '0') . ord


withPrefix :: Parser () -> Parser String -> Parser String
withPrefix prefix suffix = lexeme $ prefix *> suffix

withPrefixS :: String -> String -> Parser String
withPrefixS prefix possible = withPrefix (literal prefix) (many1 $ oneOf possible)

withPrefixS' :: [String] -> String -> Parser String
withPrefixS' prefixes possible = withPrefix allP (many1 $ oneOf possible)
  where
    allP = foldr (<|>) parserZero $ map literal prefixes
