--Six Samurai Ritual
local s,id=GetID()
local SET_SIX_SAMURAI=0x3d
local CARD_RYOMA=39843849 --Legendary Six Samurai - Ryoma

function s.initial_effect(c)
	--Ritual Summon any "Six Samurai" Ritual Monster from your hand or GY.
	--You must also Tribute Warrior monsters from your hand or field, and/or banish Warrior monsters from your GY,
	--whose total Levels equal or exceed the Level of the Ritual Monster you Ritual Summon.
	local e1=Ritual.AddProcGreater{
		handler=c,
		filter=s.ritfilter,
		matfilter=s.matfilter,
		extrafil=s.extrafil,
		extraop=s.extraop,
		location=LOCATION_HAND|LOCATION_GRAVE
	}
	--If "Legendary Six Samurai - Ryoma" you control would be destroyed by battle or card effect,
	--you can banish this card from your GY instead.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_CONTINUOUS)
	e2:SetCode(EFFECT_DESTROY_REPLACE)
	e2:SetRange(LOCATION_GRAVE)
	e2:SetTarget(s.reptg)
	e2:SetValue(s.repval)
	e2:SetOperation(s.repop)
	c:RegisterEffect(e2)
end
s.listed_series={SET_SIX_SAMURAI}
s.listed_names={CARD_RYOMA}

function s.ritfilter(c)
	return c:IsSetCard(SET_SIX_SAMURAI)
end
function s.matfilter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsType(TYPE_MONSTER)
end
function s.extrafil(e,tp,eg,ep,ev,re,r,rp,chk)
	return Duel.GetMatchingGroup(s.gyfilter,tp,LOCATION_GRAVE,0,nil)
end
function s.gyfilter(c)
	return c:IsRace(RACE_WARRIOR) and c:IsType(TYPE_MONSTER) and c:IsAbleToRemove()
end
function s.extraop(mat,e,tp,eg,ep,ev,re,r,rp,tc)
	local mat2=mat:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	mat:Sub(mat2)
	Duel.ReleaseRitualMaterial(mat)
	Duel.Remove(mat2,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_RITUAL)
end

--GY Destruction replacement for "Legendary Six Samurai - Ryoma"
function s.repfilter(c,tp)
	return c:IsFaceup() and c:IsCode(CARD_RYOMA) and c:IsLocation(LOCATION_MZONE) and c:IsControler(tp)
		and c:IsReason(REASON_BATTLE|REASON_EFFECT) and not c:IsReason(REASON_REPLACE)
end
function s.reptg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return e:GetHandler():IsAbleToRemove() and eg:IsExists(s.repfilter,1,nil,tp) end
	return Duel.SelectEffectYesNo(tp,e:GetHandler(),aux.Stringid(id,0)) --str1 in .cdb
end
function s.repval(e,c)
	return s.repfilter(c,e:GetHandlerPlayer())
end
function s.repop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Remove(e:GetHandler(),POS_FACEUP,REASON_EFFECT|REASON_REPLACE)
end