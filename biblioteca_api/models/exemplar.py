from pydantic import BaseModel, Field

class Exemplar(BaseModel):
    codigo: str = Field(
        pattern=r"^[A-Z]{2}-\d{4}$",
        description="Código do exemplar no formato XX-0000, onde X é uma letra maiúscula e 0 é um dígito",
        examples=["AB-1234"],
        title="Código do Exemplar"
    )
    status: str

    def estaDisponivel(self) -> bool:
        if self.status.lower() == "disponível":
            return True
        return False