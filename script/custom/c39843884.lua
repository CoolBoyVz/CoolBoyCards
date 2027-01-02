--Traptrix Chryso
local s,id=GetID()
local SET_HOLE=0x4c

function s.initial_effect(c)
	--When this card is Normal Summoned: You can excavate the top 5 cards of your Deck and Set as many "Hole" Normal Trap Cards among them as possible.
	--Send the remaining cards to the Graveyard.
	local e1=Effect.CreateEffect(c)
	e1:SetDescription(aux.Stringid(id,0)) --str1 in .cdb
	e1:SetCategory(CATEGORY_TOGRAVE)
	e1:SetType(EFFECT_TYPE_SINGLE|EFFECT_TYPE_TRIGGER_O)
	e1:SetCode(EVENT_SUMMON_SUCCESS)
	e1:SetTarget(s.settg)
	e1:SetOperation(s.setop)
	c:RegisterEffect(e1)
	--This card is unaffected by the effects of "Hole" Normal Trap Cards.
	local e2=Effect.CreateEffect(c)
	e2:SetType(EFFECT_TYPE_SINGLE)
	e2:SetProperty(EFFECT_FLAG_SINGLE_RANGE)
	e2:SetCode(EFFECT_IMMUNE_EFFECT)
	e2:SetRange(LOCATION_MZONE)
	e2:SetValue(s.efilter)
	c:RegisterEffect(e2)
	--During either player's turn: You can banish this card from the field and 1 "Hole" Normal Trap Card from your GY;
	--this effect becomes that Trap Card's effect when that card is activated.
	local e3=Effect.CreateEffect(c)
	e3:SetDescription(aux.Stringid(id,1)) --str2 in .cdb
	e3:SetType(EFFECT_TYPE_QUICK_O)
	e3:SetCode(EVENT_FREE_CHAIN)
	e3:SetRange(LOCATION_MZONE)
	e3:SetHintTiming(0,TIMINGS_CHECK_MONSTER_E)
	e3:SetCost(s.cpcost)
	e3:SetTarget(s.cptg)
	e3:SetOperation(s.cpop)
	c:RegisterEffect(e3)
end
s.listed_series={SET_HOLE}

function s.efilter(e,te)
	local c=te:GetHandler()
	return c:IsNormalTrap() and c:IsSetCard(SET_HOLE)
end

--Effect 1: Excavate 5, Set as many "Hole" Normal Traps as possible, send rest to GY
function s.settg(e,tp,eg,ep,ev,re,r,rp,chk)
	if chk==0 then return Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)>=5 end
end
function s.setfilter(c)
	return c:IsSetCard(SET_HOLE) and c:IsNormalTrap() and c:IsSSetable()
end
function s.setop(e,tp,eg,ep,ev,re,r,rp)
	if Duel.GetFieldGroupCount(tp,LOCATION_DECK,0)==0 then return end
	local ct=math.min(5,Duel.GetFieldGroupCount(tp,LOCATION_DECK,0))
	Duel.ConfirmDecktop(tp,ct)
	local g=Duel.GetDecktopGroup(tp,ct)
	local sg=g:Filter(s.setfilter,nil)
	local ft=Duel.GetLocationCount(tp,LOCATION_SZONE)
	if #sg>0 and ft>0 then
		if #sg>ft then
			Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_SET)
			sg=sg:Select(tp,ft,ft,nil)
		end
		Duel.SSet(tp,sg)
		g:Sub(sg)
	end
	if #g>0 then
		Duel.SendtoGrave(g,REASON_EFFECT)
	end
end

--Effect 3: Banish self from field + 1 "Hole" Normal Trap from GY -> copy effect
function s.cpfilter(c)
	return c:IsSetCard(SET_HOLE) and c:IsNormalTrap() and c:IsAbleToRemoveAsCost()
		and c:CheckActivateEffect(false,true,false)~=nil
end
function s.cpcost(e,tp,eg,ep,ev,re,r,rp,chk)
	local c=e:GetHandler()
	if chk==0 then return c:IsAbleToRemoveAsCost()
		and Duel.IsExistingMatchingCard(s.cpfilter,tp,LOCATION_GRAVE,0,1,nil) end
	Duel.Hint(HINT_SELECTMSG,tp,HINTMSG_REMOVE)
	local g=Duel.SelectMatchingCard(tp,s.cpfilter,tp,LOCATION_GRAVE,0,1,1,nil)
	local tc=g:GetFirst()
	e:SetLabelObject(tc)
	g:AddCard(c)
	Duel.Remove(g,POS_FACEUP,REASON_COST)
end
function s.cptg(e,tp,eg,ep,ev,re,r,rp,chk,chkc)
	local tc=e:GetLabelObject()
	if chkc then
		local te=e:GetLabelObject()
		local tg=te:GetTarget()
		return tg and tg(e,tp,eg,ep,ev,re,r,rp,0,chkc)
	end
	if chk==0 then return true end
	local te=tc:CheckActivateEffect(true,true,false)
	e:SetLabelObject(te)
	e:SetProperty(te:GetProperty())
	local tg=te:GetTarget()
	if tg then tg(e,tp,eg,ep,ev,re,r,rp,1) end
	Duel.ClearOperationInfo(0)
end
function s.cpop(e,tp,eg,ep,ev,re,r,rp)
	local te=e:GetLabelObject()
	if not te then return end
	local op=te:GetOperation()
	if op then op(e,tp,eg,ep,ev,re,r,rp) end
end