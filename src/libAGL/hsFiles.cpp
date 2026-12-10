// hsFiles: a file named by its path, opened as a stdio FILE or a stream,
// and the folder iterator's portable parts.

#include "hsFiles.h"
#include "hsFileStream.h"
#include "hsString.h"
#include "hsExceptions.h"
#include <string.h>

static const char* FindNameInPath(const char path[])
{
	const char*	name = strrchr(path, '/');

	if (name)
		name += 1;
	else
		name = path;
	return name;
}

hsFile::hsFile() : fPathAndName(nil), fFILE(nil)
{
}

hsFile::hsFile(const char pathAndName[]) : fPathAndName(nil), fFILE(nil)
{
	if (pathAndName)
		fPathAndName = hsStrdup(pathAndName);
}

hsFile::~hsFile()
{
	this->SetPathAndName(nil);
}

hsFile& hsFile::operator=(const hsFile& src)
{
	this->SetPathAndName(src.fPathAndName);
	return *this;
}

const char* hsFile::GetPathAndName()
{
	return fPathAndName;
}

void hsFile::SetPathAndName(const char pathAndName[])
{
	this->Close();
	if (fPathAndName) {
		delete[] fPathAndName;
		fPathAndName = nil;
	}
	if (pathAndName)
		fPathAndName = hsStrdup(pathAndName);
}

const char* hsFile::GetName()
{
	return FindNameInPath(this->GetPathAndName());
}

FILE* hsFile::OpenFILE(const char mode[], hsBool throwIfFailure)
{
	this->Close();

	const char*	path = this->GetPathAndName();

	if (path)
		fFILE = ::fopen(path, mode);
	hsThrowIfTrue(throwIfFailure && fFILE == nil);
	return fFILE;
}

hsIOStream* hsFile::OpenStream(const char mode[], hsBool throwIfFailure)
{
	FILE*	file = this->OpenFILE(mode, throwIfFailure);

	if (file) {
		hsUNIXStream*	stream = new hsUNIXStream;
		stream->SetFILE(file);
		return stream;
	}
	return nil;
}

void hsFile::Close()
{
	if (fFILE) {
		::fflush(fFILE);
		::fclose(fFILE);
		fFILE = nil;
	}
}

//////////////////////////////////////////////////////////////////////////////

hsBool hsFolderIterator::NextFileSuffix(const char suffix[])
{
	while (this->NextFile()) {
		const char*	fileSuffix = ::strrchr(this->GetFileName(), '.');
		if (fileSuffix && hsStrcasecmp(fileSuffix, suffix) == 0)
			return true;
	}
	return false;
}

int hsFolderIterator::GetPathAndName(char pathandname[])
{
	const char*	name = this->GetFileName();
	int			pathLen = ::strlen(fPath);
	int			resultLen = pathLen + ::strlen(name) + 2;

	if (pathandname) {
		::strcpy(pathandname, fPath);
		if (pathLen > 0 && pathandname[pathLen - 1] != '/')
			pathandname[pathLen++] = '/';
		::strcpy(pathandname + pathLen, name);
	}
	return resultLen;
}

FILE* hsFolderIterator::OpenFILE(const char mode[])
{
	char	fileName[kFolderIterator_MaxPath];

	(void)this->GetPathAndName(fileName);
	return ::fopen(fileName, mode);
}
