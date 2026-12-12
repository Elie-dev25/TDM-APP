"""Assemble les routeurs de tous les modules sous /api/v1."""
from fastapi import APIRouter

from app.modules.auth import router as auth
from app.modules.users import router as users
from app.modules.settings import router as settings
from app.modules.audit import router as audit
from app.modules.clients import router as clients
from app.modules.suppliers import router as suppliers
from app.modules.products import router as products
from app.modules.had import router as had
from app.modules.proformas import router as proformas
from app.modules.invoices import router as invoices
from app.modules.containers import router as containers
from app.modules.quotations import router as quotations
from app.modules.tdm_invoices import router as tdm_invoices
from app.modules.sgs import router as sgs
from app.modules.archives import router as archives
from app.modules.hr import router as hr
from app.modules.print_templates import router as print_templates

api_router = APIRouter()

api_router.include_router(auth.router, prefix="/auth", tags=["Authentification"])
api_router.include_router(users.router, prefix="/users", tags=["Utilisateurs et droits"])
api_router.include_router(settings.router, prefix="/settings", tags=["Paramètres société"])
api_router.include_router(audit.router, prefix="/audit", tags=["Journal"])
api_router.include_router(clients.router, prefix="/clients", tags=["Clients"])
api_router.include_router(suppliers.router, prefix="/suppliers", tags=["Fournisseurs"])
api_router.include_router(products.router, prefix="/products", tags=["Catalogue produits"])
api_router.include_router(had.router, prefix="/had", tags=["Registre H.A.D"])
api_router.include_router(proformas.router, prefix="/proformas", tags=["Proformas"])
api_router.include_router(invoices.router, prefix="/invoices", tags=["Factures commerciales"])
api_router.include_router(containers.router, prefix="/containers", tags=["Conteneurs"])
api_router.include_router(quotations.router, prefix="/quotations", tags=["Cotations"])
api_router.include_router(tdm_invoices.router, prefix="/tdm-invoices", tags=["Facture TDM"])
api_router.include_router(sgs.router, prefix="/sgs", tags=["Analyse SGS"])
api_router.include_router(archives.router, prefix="/archives", tags=["Archivage"])
api_router.include_router(hr.router, prefix="/hr", tags=["RH et paie"])
api_router.include_router(print_templates.router, prefix="/print-templates", tags=["Modèles d'impression"])
