package enrich

import (
	"os"
	"testing"

	"github.com/jr55go/Artie/db"
)

func TestMain(m *testing.M) {
	db.SuffixTestDatabase("enrich")
	os.Exit(m.Run())
}
