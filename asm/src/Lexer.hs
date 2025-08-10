module Lexer
  ( whitespace
  , symbol
  , symbol'
  , literal
  , literal'
  , numLit
  , regLit
  , cregLit
  , labelName
  , labelDef
  , labelWithDir
  , comment
  , comma
  , colon
  , lparen
  , rparen
  , eol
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

-- characters
comment :: Parser Char
comment = symbol' ';' <?> "comment"

comma :: Parser Char
comma = symbol' ',' <?> "comma"

colon :: Parser Char
colon = symbol' ':' <?> "colon"

lparen :: Parser Char
lparen = symbol' '(' <?> "lparen"

rparen :: Parser Char
rparen = symbol' ')' <?> "rparen"

eol :: Parser ()
eol = (symbol '\n' <|> eof) <?> "end of line"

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


labelName :: Parser String
labelName = many1 (alphaNum <|> oneOf "_@") <?> "label"


labelDef :: Parser String
labelDef = (labelName <* colon) <?> "label definition"


labelWithDir :: Parser (String, Char)
labelWithDir = ((,) <$> show <$> numLit <*> oneOf "fb") <?> "label with direction"


readNumChar :: String -> Int
readNumChar (c:[]) = readNumChar' c
readNumChar _ = error "must call readNumChar with a String of length 1"

readNumChar' :: Char -> Int
readNumChar' c = ord c - ord '0'


withPrefix :: Parser a -> Parser String -> Parser String
withPrefix prefix suffix = lexeme $ prefix *> suffix

withPrefixS :: String -> String -> Parser String
withPrefixS prefix possible = withPrefix (literal prefix) (many1 $ oneOf possible)

withPrefixS' :: [String] -> String -> Parser String
withPrefixS' prefixes possible = withPrefix allP (many1 $ oneOf possible)
  where
    allP = foldr (<|>) parserZero $ map literal prefixes
