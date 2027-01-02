--Airenvoy Parshath
local s,id=GetID()
local SET_PARSHATH=0x10a
local CARD_SANCTUARY=56433456 --The Sanctuary in the Sky

function s.initial_effect(c)
	--Enable Pendulum Summon
	Pendulum.AddProcedure(c)
	--Pendulum Effect: During your Main Phase:
	--You can Fusion Summon 1 "Parshath" Fusion Monster using this card and monsters from your hand or field as material,
	--and if you control "The Sanctuary in the Sky", you can also banish monsters from your GY as material.
	local fparams={
		fusfilter=aux.FilterBoolFunction(Card.IsSetCard,SET_PARSHATH),
		gc=Fusion.ForcedHandler,
		matfilter=s.pmatfilter,
		extrafil=s.fextra,
		extraop=s.extraop,
		extratg=s.extratg
	}
	local pe1=Effect.CreateEffect(c)
	pe1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	pe1:SetCategory(CATEGORY_SPECIAL_SUMMON|CATEGORY_FUSION_SUMMON)
	pe1:SetType(EFFECT_TYPE_IGNITION)
	pe1:SetRange(LOCATION_PZONE)
	pe1:SetCountLimit(1,id)
	pe1:SetTarget(Fusion.SummonEffTG(fparams))
	pe1:SetOperation(Fusion.SummonEffOP(fparams))
	c:RegisterEffect(pe1)
	--Monster Effect 1: If a Fairy monster you control battles (Quick Effect):
	--You can discard this card from your hand; you gain LP equal to the ATK of that Fairy monster.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e1:SetCategory(CATEGORY_RECOVER)
	e1:SetType(EFFECT_TYPE_QUICK_O)
	e1:SetCode(EVENT_PRE_DAMAGE_CALCULATE)
	e1:SetRange(LOCATION_HAND)
	e1:SetCondition(s.lpcon)
	e1:SetCost(s.lpcost)
	e1:SetTarget(s.lptg)
	e1:SetOperation(s.lpop)
	c:RegisterEffect(e1)
	--Monster Effect 2: If this card is Normal or Special Summoned:
	--You can add 1 "Parshath" card from your Deck to your hand.
	local e2=Effect.CreateEffect(c)
	e2:SetDescription(aux.Stringid(id,2)) --str3 in .cdb
	e2:SetCategory(CATEGORY_TOHAND|CATEGORY_SEARCH)
	e2:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e2:SetProperty(EFFECT_FLAG_DELAY)
	e2:SetCode(EVENT_SUMMON_SUCCESS)
	e2:SetCountLimit(1,{id,1})
	e2:SetTarget(s.thtg)
	e2:SetOperation(s.thop)
	c:RegisterEffect(e2)
	local e2b=e2:Clone()
	e2b:SetCode(EVENT_SPSUMMON_SUCCESS)
	c:RegisterEffect(e2b)
	--Monster Effect 3: If your "Parshath" monster inflicts battle damage to your opponent while "The Sanctuary in the Sky" is on the field:
	--You can banish this card from your face-up Extra Deck; draw 1 card.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,3)) --str4 in .cdb
	e3:SetCategory(CATEGORY_DRAW)
	e3:SetType(EFFECT_TYPE_FIELD|EFFECT_TYPE_TRIGGER_O)
	e3:SetProperty(EFFECT_FLAG_PLAYER_TARGET)
	e3:SetCode(EVENT_BATTLE_DAMAGE)
	e3:SetRange(LOCATION_EXTRA)
	e3:SetCountLimit(1,{id,2})
	e3:SetCondition(s.drcon)
	e3:SetCost(aux.bfgcost)
	e3:SetTarget(s.drtg)
	e3:SetOperation(s.drop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_PARSHATH}
s.listed_names={CARD_SANCTUARY}

--Pendulum Fusion material helpers
function s.pmatfilter(c)
	return c:IsLocation(LOCATION_HAND|LOCATION_MZONE|LOCATION_PZONE)
end
function s.fextra(e,tp,mg)
	local c=e:GetHandler()
	local eg=Group.FromCards(c)
	if Duel.IsExistingMatchingCard(aux.FaceupFilter(Card.IsCode,CARD_SANCTUARY),tp,LOCATION_ONFIELD,0,1,nil)
		and not Duel.IsPlayerAffectedByEffect(tp,CARD_SPIRIT_ELIMINATION) then
		local g=Duel.GetMatchingGroup(Fusion.IsMonsterFilter(Card.IsAbleToRemove),tp,LOCATION_GRAVE,0,nil)
		eg:Merge(g)
	end
	return eg
end
function s.extraop(e,tc,tp,sg)
	local rg=sg:Filter(Card.IsLocation,nil,LOCATION_GRAVE)
	if #rg>0 then
		Duel.Remove(rg,POS_FACEUP,REASON_EFFECT|REASON_MATERIAL|REASON_FUSION)
		sg:Sub(rg)
	end
end
function s.extratg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return true end
	Duel.SetOperationInfo(0,CATEGORY_REMOVE,nil,0,tp,LOCATION_GRAVE)
end

--Monster Effect 1: Fairy monster you control battles -> discard to gain LP equal to its ATK
function s.lpcon(e,tp,eg,ep,ev,re,r,rp)
	local tc=Duel.GetAttacker()
	local bc=Duel.GetAttackTarget()
	if not bc then return false end
	if tc:IsControler(1-tp) then tc,bc=bc,tc end
	if tc and tc:IsControler(tp) and tc:IsFaceup() and tc:IsRace(RACE_FAIRY) and tc:GetAttack()>0 then
		e:SetLabelObject(tc)
		return true
	end
	return false
end
function s.lpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsDiscardable() end
	Duel.SendtoGrave(c,REASON_COST|REASON_DISCARD)
end
function s.lptg(e,tp,eg,ep,ev,re,r,rp,chk)
	local tc=e:GetLabelObject()
	if chk==0 then return tc and tc:GetAttack()>0 end
	local atk=tc:GetAttack()
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(atk)
	Duel.SetOperationInfo(0,CATEGORY_RECOVER,nil,0,tp,atk)
end
function s.lpop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Recover(p,d,REASON_EFFECT)
end

--Monster Effect 2: Normal/Special Summoned -> add 1 "Parshath" card from Deck to hand
function s.thfilter(c)
	return c:IsSetCard(SET_PARSHATH) and c:IsAbleToHand()
end
function s.thtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsExistingMatchingCard(s.thfilter,tp,LOCATION_DECK,0,1,nil) end
	Duel.SetOperationInfo(0,CATEGORY_TOHAND,nil,1,tp,LOCATION_DECK)
end
function s.thop(e,tp,eg,ep,ev,re,r,rp)
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_ATOHAND)
	local g=Duel.SelectMatchingCard(tp,s.thfilter,tp,LOCATION_DECK,0,1,1,nil)
	if #g>0 then
		Duel.SendtoHand(g,nil,REASON_EFFECT)
		Duel.ConfirmCards(1-tp,g)
	end
end

--Monster Effect 3: Your "Parshath" monster inflicts battle damage while "The Sanctuary in the Sky" is on the field
function s.drcon(e,tp,eg,ep,ev,re,r,rp)
	if ep==tp then return false end
	local c=e:GetHandler()
	local rc=eg:GetFirst()
	return c:IsFaceup() and rc and rc:IsControler(tp) and rc:IsSetCard(SET_PARSHATH)
		and Duel.IsEnvironment(CARD_SANCTUARY)
end
function s.drtg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.IsPlayerCanDraw(tp,1) end
	Duel.SetTargetPlayer(tp)
	Duel.SetTargetParam(1)
	Duel.SetOperationInfo(0,CATEGORY_DRAW,nil,0,tp,1)
end
function s.drop(e,tp,eg,ep,ev,re,r,rp)
	local p,d=Duel.GetChainInfo(0,CHAININFO_TARGET_PLAYER,CHAININFO_TARGET_PARAM)
	Duel.Draw(p,d,REASON_EFFECT)
end