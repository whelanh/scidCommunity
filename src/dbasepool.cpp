/*
# Copyright (C) 2015 Fulvio Benini

* This file is part of Scid (Shane's Chess Information Database).
*
* Scid is free software: you can redistribute it and/or modify
* it under the terms of the GNU General Public License as published by
* the Free Software Foundation, either version 3 of the License, or
* (at your option) any later version.
*
* Scid is distributed in the hope that it will be useful,
* but WITHOUT ANY WARRANTY; without even the implied warranty of
* MERCHANTABILITY or FITNESS FOR A PARTICULAR PURPOSE.  See the
* GNU General Public License for more details.
*
* You should have received a copy of the GNU General Public License
* along with Scid.  If not, see <http://www.gnu.org/licenses/>.
*/

#include "dbasepool.h"
#include "ui.h"
#include "scidbase.h"

#include <memory>



//Current database
scidBaseT* db = nullptr;

namespace {
// The pool starts with the slots the interface has always had: eight for
// databases and one for the clipbase, which keeps handle 9. When every slot is
// in use the pool grows instead of refusing the database: how many databases
// can be open is a memory question, not a constant. Handles are stable because
// a closed database keeps its slot and the slot is reused.
const int INITIAL_SLOTS = 9;
const int CLIPBASE_NUM = INITIAL_SLOTS - 1;

// unique_ptr, because pointers into the pool must survive the vector growing.
std::vector<std::unique_ptr<scidBaseT>> dbList;
}


void DBasePool::init() {
	dbList.reserve(INITIAL_SLOTS);
	for (int i = 0; i < INITIAL_SLOTS; i++)
		dbList.emplace_back(new scidBaseT);
	DBasePool::clearClipBase();
	DBasePool::switchCurrent(dbList[CLIPBASE_NUM].get());
}

void DBasePool::clearClipBase() {
	auto clipbase = dbList[CLIPBASE_NUM].get();
	clipbase->open("MEMORY", FMODE_Create, "<clipbase>");
	clipbase->setExtraInfo("type", "2");
}

void DBasePool::closeAll() {
	dbList.clear();
}

int DBasePool::find(const char* filename) {
	for (size_t i = 0, n = dbList.size(); i < n; i++) {
		if (dbList[i]->inUse && dbList[i]->getFileName() == filename)
			return static_cast<int>(i) + 1;
	}
	return 0;
}

scidBaseT* DBasePool::getBase(int baseHandle) {
	if (baseHandle < 1 || static_cast<size_t>(baseHandle) > dbList.size())
		return 0;
	scidBaseT* res = dbList[baseHandle - 1].get();
	return res->inUse ? res : 0;
}

int DBasePool::getClipBase() {
	return CLIPBASE_NUM + 1;
}

scidBaseT* DBasePool::getFreeSlot() {
	for (size_t i = 0, n = dbList.size(); i < n; i++) {
		if (!dbList[i]->inUse) { return dbList[i].get(); }
	}
	dbList.emplace_back(new scidBaseT);
	return dbList.back().get();
}

std::vector<int> DBasePool::getHandles() {
	std::vector<int> res;
	for (size_t i = 0, n = dbList.size(); i < n; i++) {
		if (dbList[i]->inUse) res.push_back(static_cast<int>(i) + 1);
	}
	return res;
}

int DBasePool::switchCurrent(scidBaseT* dbase) {
	static int currentBase = 0;
	if (dbase != 0) {
		for (size_t i = 0, n = dbList.size(); i < n; i++) {
			if (dbList[i].get() == dbase) {
				currentBase = static_cast<int>(i);
				db = dbase;
				break;
			}
		}
	}
	return currentBase + 1;
}
