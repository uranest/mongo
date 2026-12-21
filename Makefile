# mongo
NAME     := mongo
HAS      := mongoc-1.0 bson-1.0
COPY     := mongoc-1.0 bson-1.0 mongocrypt utf8proc
APT      := libmongoc-dev libmongoc-1.0-0 libbson-dev libbson-1.0-0 libmongocrypt0
DNF      := mongo-c-driver-devel mongo-c-driver
PACMAN   := mongo-c-driver
ZYPPER   := mongo-c-driver-devel
APK      := mongo-c-driver mongo-c-driver-dev
BREW     := mongo-c-driver
CHOCO    := mongo-c-driver
WINGET   := MongoDB.Server
SCOOP    := mongodb
INSTALL  := pkg
OPTIONAL := 0
LLAMA    ?= /tmp/llama.cpp
OSNOTE   := linux macos windows, every arch

# Native C libraries for this ura package.
#   make / make native   install the C library if it is missing
#   make check           report os, arch, and whether the library is present
#   make clean           drop ./native copies

.PHONY: all native check clean help server

all: native

help:
	@echo "make         install the C library if it is missing ($(OSNOTE))"
	@echo "make server  install mongod if missing, then listen on 27017"
	@echo "make check   report os, arch, and whether the library is present"
	@echo "make clean   remove ./native copies"

server:
	@sh "$(CURDIR)/server.sh"

native:
	@HAS="$(HAS)" APT="$(APT)" DNF="$(DNF)" PACMAN="$(PACMAN)" ZYPPER="$(ZYPPER)" \
	 APK="$(APK)" BREW="$(BREW)" CHOCO="$(CHOCO)" WINGET="$(WINGET)" SCOOP="$(SCOOP)" \
	 COPY="$(COPY)" NAME="$(NAME)" INSTALL="$(INSTALL)" OPTIONAL="$(OPTIONAL)" \
	 LLAMA="$(LLAMA)" LIBDIRS="$(LIBDIRS)" sh "$(CURDIR)/native.sh"

check:
	@HAS="$(HAS)" CHECK=1 NAME="$(NAME)" LLAMA="$(LLAMA)" LIBDIRS="$(LIBDIRS)" sh "$(CURDIR)/native.sh"

clean:
	rm -rf native/*.so native/*.so.* native/*.dylib native/*.dll native/*.a native/*.lib
