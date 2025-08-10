module Tokens
  ( LabelRef (..)
  , LabelDef (..)
  , Token (..)
  ) where

data LabelRef = LabelName String
              | LabelWithDir Int Char
              deriving (Show)

data LabelDef = LabelDef String
              deriving (Show)

data Token = TLabel LabelDef
           | TMacro
           | TInst
           | TTest LabelRef
           deriving (Show)
